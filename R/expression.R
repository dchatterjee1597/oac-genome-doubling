# These rules apply to expression file headers only. Never assign WGD by alias.
expression_key <- function(x) {
  x <- sub("^HUMAN_GRCh38_full_analysis_set_plus_decoy_hla_RNA_seq_", "", x)
  x <- sub("[.]converted_counts[.]tsv$", "", x)
  x <- sub("^WTSI[.]OESO_", "WTSI-OESO_", x)
  x <- sub("_1pre$", "_1", x)
  unique_ids(x, "Canonical sample keys")
  x
}

read_expression <- function(path, counts = TRUE) {
  x <- read_table(path)
  ids <- x[[1L]]
  unique_ids(ids, "Gene IDs")
  require_valid(all(grepl("^ENSG[0-9]{11}$", ids)), "Invalid Ensembl gene ID")
  keys <- expression_key(names(x)[-1L])
  values <- vapply(x[-1L], numbers, numeric(nrow(x)), label = "Expression",
                   nonnegative = TRUE, whole = counts)
  matrix(values, nrow = length(ids), dimnames = list(ids, keys))
}

validate_expression <- function(counts, fpkm, training) {
  require_valid(setequal(rownames(counts), rownames(fpkm)), "FPKM gene set mismatch")
  require_valid(setequal(colnames(training), colnames(fpkm)) &&
                  all(colnames(training) %in% colnames(counts)), "Sample set mismatch")
  require_valid(all(rownames(training) %in% rownames(counts)), "Unknown training gene")
  # Independently identify each training column by its full count vector.
  reference <- counts[rownames(training), , drop = FALSE]
  matched <- vapply(colnames(training), function(key) {
    hit <- which(colSums(reference != training[, key]) == 0L)
    require_valid(length(hit) == 1L, "Missing or ambiguous training profile")
    require_valid(colnames(reference)[hit] == key, "Training label disagrees with counts")
    colnames(reference)[hit]
  }, character(1))
  aligned <- counts[rownames(fpkm), colnames(fpkm), drop = FALSE]
  require_valid(!any(fpkm > 0 & aligned == 0), "Positive FPKM paired with zero counts")
  data.frame(training_key = names(matched), count_key = unname(matched),
             matching_genes = nrow(training))
}

metadata_summary <- function(path) {
  x <- read_table(path)
  require_valid(identical(names(x), c("sample", "rna", "wgd")), "Metadata schema mismatch")
  unique_ids(x$sample, "Metadata sample IDs")
  require_valid(all(x$rna %in% c("Yes", "No")) &&
                  all(x$wgd %in% c("Yes", "No", "?", "")), "Unknown metadata label")
  calls <- x$wgd[x$rna == "Yes"]
  c(metadata_rows = nrow(x), rna_marked = length(calls), wgd_yes = sum(calls == "Yes"),
    wgd_no = sum(calls == "No"), wgd_unknown = sum(calls == "?"),
    wgd_blank = sum(calls == ""))
}
