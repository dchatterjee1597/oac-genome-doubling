stat_fields <- c("baseMean", "log2FoldChange", "lfcSE", "stat", "pvalue", "padj")

read_ranked <- function(path, annotated = FALSE) {
  x <- read_table(path)
  names(x)[1L] <- "gene"
  unique_ids(x$gene, "Ranked gene IDs")
  fields <- c("gene", stat_fields, "symbol", if (annotated) "biotype")
  require_valid(identical(names(x), fields), "Unexpected ranked table schema")
  for (field in stat_fields) x[[field]] <- numbers(x[[field]], field)
  require_valid(all(x$baseMean >= 0 & x$lfcSE >= 0 &
                      x$pvalue >= 0 & x$pvalue <= 1 & x$padj >= 0 & x$padj <= 1),
                "Invalid ranked statistics")
  rownames(x) <- x$gene
  x
}

compare_ranked <- function(x, ref) {
  require_valid(setequal(x$gene, ref$gene), "Ranked gene set mismatch")
  for (field in stat_fields) {
    a <- x[[field]]
    b <- ref[x$gene, field]
    # Relative tolerance preserves sensitivity even for extremely small p-values.
    require_valid(all(abs(a - b) <= 1e-10 * pmax(abs(a), abs(b))),
                  paste("Ranked statistic mismatch in", field))
  }
}

validate_ranked <- function(ranked, annotated, coding, counts, training) {
  require_valid(all(ranked$gene %in% rownames(counts)), "Ranked gene absent from counts")
  require_valid(all(annotated$biotype %in% c("Protein coding", "LncRNA", "Pseudogene")),
                "Unexpected gene annotation")
  compare_ranked(annotated, ranked)
  subset <- annotated[annotated$biotype == "Protein coding", , drop = FALSE]
  compare_ranked(coding, subset)
  require_valid(all(coding$biotype == "Protein coding") &&
                  all(rownames(training) %in% coding$gene), "Coding subset mismatch")
  c(exported = nrow(ranked), below_001 = sum(ranked$padj < 0.01),
    coding = nrow(coding), lncrna = sum(annotated$biotype == "LncRNA"),
    pseudogene = sum(annotated$biotype == "Pseudogene"),
    coding_positive = sum(coding$log2FoldChange > 0),
    coding_negative = sum(coding$log2FoldChange < 0))
}
