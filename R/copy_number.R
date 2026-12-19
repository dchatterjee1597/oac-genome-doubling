# Inputs are pre-segmented probe observations. Preserve the observed endpoints.
segment_runs <- function(chromosome, position, log_r) {
  require_valid(length(chromosome) > 0 && length(chromosome) == length(position) &&
                  length(position) == length(log_r), "Invalid probe vectors")
  chrom <- sub("^chr", "", as.character(chromosome))
  require_valid(all(chrom %in% c(as.character(1:23), "X", "Y")),
                "Unrecognised chromosome")
  keep <- chrom %in% as.character(1:22)
  require_valid(any(keep), "No autosomal probes")
  chr <- as.integer(chrom[keep])
  pos <- numbers(position[keep], "Probe positions", whole = TRUE)
  value <- numbers(log_r[keep], "Segmented log ratio")
  same_chr <- diff(chr) == 0
  require_valid(all(pos > 0) && all(diff(chr) >= 0) && all(diff(pos)[same_chr] > 0),
                "Expected chromosomes in order and strictly increasing positive positions")
  start <- which(c(TRUE, !same_chr | diff(value) != 0))
  end <- c(start[-1L] - 1L, length(chr))
  data.frame(Chromosome = chr[start], Start = pos[start], End = pos[end],
             Num_Probes = end - start + 1L, Segment_Mean = value[start])
}

read_profile <- function(path) {
  header <- strsplit(readLines(path, n = 1L), "\t", fixed = TRUE)[[1L]]
  columns <- c("Chromosome", "Position", "segmented LogR")
  require_valid(!anyDuplicated(header) && all(columns %in% header),
                "Missing or duplicate probe columns")
  classes <- rep("NULL", length(header))
  classes[match(columns, header)] <- c("character", "numeric", "numeric")
  x <- read.delim(path, colClasses = classes, quote = "", fill = FALSE,
                  check.names = FALSE, row.names = NULL)
  segments <- segment_runs(x$Chromosome, x$Position, x[["segmented LogR"]])
  list(segments = segments, raw = nrow(x), autosomal = sum(segments$Num_Probes))
}

compare_segments <- function(observed, path) {
  ref <- read_table(path)
  require_valid(identical(names(ref), names(observed)) && nrow(ref) == nrow(observed),
                "Segment schema or count mismatch")
  for (key in names(ref)) {
    delta <- abs(observed[[key]] - numbers(ref[[key]], key))
    tolerance <- if (key == "Segment_Mean") 1e-12 else 0
    require_valid(all(delta <= tolerance), paste("Segment mismatch in", key))
  }
  max(delta)
}
