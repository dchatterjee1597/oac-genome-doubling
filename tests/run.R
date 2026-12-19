options(warn = 2)
source("R/workflow.R")
n <- 0L
check <- function(ok) {
  stopifnot(isTRUE(ok))
  n <<- n + 1L
}
reject <- function(expr, pattern) {
  err <- tryCatch({ force(expr); NULL }, error = identity)
  if (!inherits(err, "error") || !grepl(pattern, conditionMessage(err), fixed = TRUE)) {
    stop("Expected rejection: ", pattern)
  }
  n <<- n + 1L
}

# All test inputs are synthetic. Keep temporary output separate from actual runs.
run_tests <- function() {
  out <- tempfile("reconstruction-")
  on.exit(unlink(out, recursive = TRUE))
  fixture <- demo_files()
  m <- reconstruct(fixture, out, demo_expected)
  check(m["coding_positive"] == 1 && m["coding_negative"] == 1)
  check(m["total_at_least_five"] == 4)
  check(file.exists(file.path(out, "session.txt")))
  reject(assert_metrics(m, c(libraries = 4)), "libraries")
  reject(assert_metrics(m, c(missing = 1)), "missing")

  seg <- read_profile(fixture$profiles$benchmark)$segments
  check(identical(seg$Num_Probes, c(2L, 1L, 1L, 2L)))
  check(identical(seg$Start, c(10, 40, 80, 12)))
  check(nrow(segment_runs(c("chr1", "X", "23", "Y"), 1:4, rep(0, 4))) == 1)
  check(nrow(segment_runs(c(1, 1), 1:2, c(1, 1 + 1e-13))) == 2)
  reject(segment_runs("MT", 1, 0), "Unrecognised")
  reject(segment_runs("X", 1, 0), "No autosomal")
  reject(segment_runs(c(2, 1), 1:2, c(0, 0)), "in order")
  reject(segment_runs(c(1, 1), c(2, 2), c(0, 0)), "increasing")
  reject(segment_runs(1, 0, 1), "positive positions")
  reject(segment_runs(1, 1.5, 1), "integers")
  reject(segment_runs(1, 1, Inf), "finite")
  reject(compare_segments(transform(seg, Start = Start + 1), fixture$segments), "Start")
  reject(compare_segments(transform(seg, Segment_Mean = Segment_Mean + 1e-6),
                          fixture$segments), "Segment_Mean")

  counts <- read_expression(fixture$counts)
  fpkm <- read_expression(fixture$fpkm, FALSE)
  training <- read_expression(fixture$training)
  check(identical(expression_key(c("WTSI.OESO_DEMO_1pre", "DEMO_2post")),
                  c("WTSI-OESO_DEMO_1", "DEMO_2post")))
  reject(expression_key(c("DEMO_1pre", "DEMO_1")), "unique")
  reject(read_expression(fixture$fpkm), "integers")
  bad <- file.path(out, "bad.csv")
  for (value in c("-1", "NaN", "NA", "Inf", "missing", "0.2", "")) {
    writeLines(c("gene,S", paste0("ENSG99999999991,", value)), bad)
    reject(read_expression(bad), "Expression")
  }
  writeLines(c("gene,S", "ENSG99999999991,1", "ENSG99999999991,2"), bad)
  reject(read_expression(bad), "Gene IDs")
  reject(validate_expression(counts, fpkm[-1, ], training), "gene set")
  reject(validate_expression(counts, fpkm[, 1, drop = FALSE], training), "Sample set")
  reject(validate_expression(counts, fpkm + 1, training), "zero counts")
  altered <- training
  altered[1, 1] <- 999
  reject(validate_expression(counts, fpkm, altered), "ambiguous")
  swapped <- training
  colnames(swapped) <- rev(colnames(training))
  reject(validate_expression(counts, fpkm, swapped), "label disagrees")
  duplicated_sample <- cbind(counts, duplicate = counts[, 1])
  reject(validate_expression(duplicated_sample, fpkm, training), "ambiguous")

  ranked <- read_ranked(fixture$ranked)
  anno <- read_ranked(fixture$annotations, TRUE)
  coding <- read_ranked(fixture$coding, TRUE)
  reject(compare_ranked(anno[-1, ], ranked), "gene set")
  anno$pvalue[1] <- 1e-24
  altered <- anno
  altered$pvalue[1] <- 2e-24
  reject(compare_ranked(altered, anno), "pvalue")
  reject(compare_ranked(transform(coding, stat = stat + 1), coding), "stat")
  writeLines(c("sample,rna,wgd", "DEMO,Yes,Maybe"), bad)
  reject(metadata_summary(bad), "Unknown metadata")
}
run_tests()
source("tests/transcriptome.R")
source("tests/biology.R")
message(n, " R checks passed.")
