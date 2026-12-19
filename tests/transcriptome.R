# Loaded by tests/run.R. Cross-check the small Gram-matrix solver against SVD.
test_transcriptome <- function() {
  fixture <- synthetic_panel()
  x <- fixture$counts
  ids <- colnames(x)
  info <- data.frame(key = ids, id = sprintf("L%02d", seq_along(ids)),
                     group = sub("_.*", "", ids), training = ids %in% fixture$training_keys)
  obj <- qc_cohort(x, info)
  q <- obj$qc
  check(identical(q$id, info$id))
  check(all(is.finite(q$ratio_depth)))
  check(abs(mean(log(q$ratio_depth)) - mean(log(colSums(x)))) < 1e-10)
  check(all(q$top10_fraction > 0 & q$top10_fraction < 1))
  check(grepl("concentration", q$review[1]))
  check(all(robust_score(rep(1, 5)) == 0))
  check(is.na(rank_rho(c(1, 1), 1:2)))
  check(obj$summary$min_libraries == 3 && sum(obj$genes$top_variable) == 500)
  cpm <- t(t(x) / colSums(x)) * 1e6
  keep <- rowSums(cpm >= 1) >= 3
  log_x <- log2(1 + cpm[keep, ])
  ref <- prcomp(t(log_x), center = TRUE, scale. = FALSE)
  check(max(abs(obj$spectrum$fraction - ref$sdev^2 / sum(ref$sdev^2))) < 1e-10)
  check(max(abs(dist(ref$x[, 1:2]) - dist(q[, c("PC1", "PC2")]))) < 1e-8)
  check(max(abs(cor(log_x) - obj$correlation)) < 1e-10)
  check(all(obj$tree$order == order(q$cluster_order)))
  check(all(diff(obj$tree$height) >= -1e-12))
  check(abs(sum(obj$spectrum$fraction) - 1) < 1e-10)
  # A column-wide multiplier should leave CPM ordination invariant.
  scaled <- x
  scaled[, 1] <- scaled[, 1] * 3
  y <- qc_cohort(scaled, info)
  check(max(abs(dist(q[, c("PC1", "PC2")]) - dist(y$qc[, c("PC1", "PC2")]))) < 1e-8)
  check(max(abs(q$median_r - y$qc$median_r)) < 1e-10)
  zero <- x
  zero[, 2] <- 0
  reject(qc_cohort(zero, info), "Zero-depth")
  reject(qc_cohort(x, info[12:1, ]), "aligned")
  reject(qc_cohort(x - 0.1, info), "Invalid raw")
  reject(qc_cohort(x[, 1:2], info[1:2, ]), "three aligned")
  reject(ordination(matrix(rep(1:4, 3), 4)), "two variable")
  reject(js_value("<script>"), "Unsafe chart label")

  meta <- data.frame(sample = c("Example_1pre", "PDdemo", "Exact"),
                     rna = c("Yes", "No", "Yes"), wgd = c("?", "", "No"))
  links <- reconcile_samples(c("Example_1", "PRdemo", "Exact"), "Exact", meta)
  check(identical(links$link, c("suffix_candidate", "counts_only", "exact_key", "metadata_only")))
  check(is.na(links$recorded_call[2]) && links$recorded_call[1] == "?")
  meta$sample[2] <- "Example_1"
  reject(reconcile_samples("Example_1", "Example_1", meta), "unique")
  root <- tempfile("stage3-")
  on.exit(unlink(root, recursive = TRUE))
  sets <- transcriptome(x, fixture$training_keys, fixture$metadata, root, TRUE)
  check(identical(unname(vapply(sets, function(a) nrow(a$qc), integer(1))), c(12L, 8L, 8L, 6L)))
  html <- paste(readLines(file.path(root, "index.html")), collapse = "\n")
  check(!grepl("@@|ExampleA_1|feature0001|NaN|Infinity", html))
  check(grepl("Synthetic example", html, fixed = TRUE))
  check(all(file.exists(file.path(root, names(sets), "merges.csv"))))
}
test_transcriptome()
