# Header reconciliation documents candidate links. The unsupervised analysis
# never reads WGD as a feature, exclusion rule or training response.
reconcile_samples <- function(ids, training, metadata) {
  unique_ids(ids, "Count keys")
  unique_ids(training, "Training keys")
  require_valid(all(training %in% ids), "Unmatched training key")
  key <- expression_key(metadata$sample)
  universe <- union(ids, key)
  i <- match(universe, key)
  j <- match(universe, ids)
  link <- ifelse(is.na(i), "counts_only", ifelse(is.na(j), "metadata_only",
                 ifelse(metadata$sample[i] == universe, "exact_key", "suffix_candidate")))
  data.frame(id = ifelse(is.na(j), NA_character_, sprintf("L%02d", j)),
             key = universe, training = universe %in% training,
             workbook = metadata$sample[i], link = link, rna = metadata$rna[i],
             recorded_call = metadata$wgd[i], stringsAsFactors = FALSE)
}

# Robust screens are descriptive. Suppress a rule when there is no spread.
robust_score <- function(x) {
  spread <- mad(x)
  if (spread == 0) return(rep(0, length(x)))
  (x - median(x)) / spread
}

rank_rho <- function(x, y) {
  if (length(unique(x)) < 2 || length(unique(y)) < 2) return(NA_real_)
  cor(x, y, method = "spearman")
}

# Work in sample space. Every gene is centred across libraries without
# scaling to unit variance. Fix arbitrary component signs for reproducibility.
ordination <- function(log_expr) {
  centered <- log_expr - rowMeans(log_expr)
  eig <- eigen(crossprod(centered), symmetric = TRUE)
  v <- pmax(eig$values, 0)
  require_valid(v[2] > v[1] * 1e-12, "Need at least two variable components")
  pcs <- eig$vectors[, 1:2, drop = FALSE]
  for (i in 1:2) {
    if (pcs[which.max(abs(pcs[, i])), i] < 0) pcs[, i] <- -pcs[, i]
  }
  scores <- sweep(pcs, 2, sqrt(v[1:2]), "*")
  dimnames(scores) <- list(colnames(log_expr), c("PC1", "PC2"))
  list(scores = scores, variance = v / sum(v))
}

# Keep the selected gene set fixed while testing a less composition-sensitive
# size factor. A common scale puts the pseudocount near the same abundance.
ratio_check <- function(counts, depth, keep, pc) {
  common <- rowSums(counts > 0) == ncol(counts)
  if (sum(common) < 2) return(NULL)
  logged <- log(counts[common, , drop = FALSE])
  offsets <- apply(logged - rowMeans(logged), 2, median)
  effective <- exp(offsets - mean(offsets) + mean(log(depth)))
  alt <- ordination(log2(1 + sweep(counts[keep, , drop = FALSE], 2, effective / 1e6, "/")))
  list(common = sum(common), effective = effective, alt = alt,
       rho = rank_rho(as.numeric(dist(pc$scores)), as.numeric(dist(alt$scores))))
}

qc_cohort <- function(counts, info) {
  require_valid(ncol(counts) >= 3 && identical(colnames(counts), info$key),
                "Need at least three aligned libraries")
  require_valid(all(is.finite(counts)) && all(counts >= 0) &&
                  all(counts == floor(counts)), "Invalid raw counts")
  depth <- colSums(counts)
  require_valid(all(depth > 0), "Zero-depth library")
  cpm <- sweep(counts, 2, depth / 1e6, "/")
  minimum <- max(2L, ceiling(ncol(counts) / 5))
  keep <- rowSums(cpm >= 1) >= minimum
  require_valid(sum(keep) >= 2, "Insufficient expressed genes")
  expr <- log2(1 + cpm[keep, , drop = FALSE])
  require_valid(all(apply(expr, 2, sd) > 0), "Constant expression profile")
  colnames(expr) <- info$id
  variance <- rowSums((expr - rowMeans(expr))^2) / (ncol(expr) - 1)
  top <- head(order(-variance, rownames(expr)), 500L)
  pc <- ordination(expr)
  variable_pc <- ordination(expr[top, , drop = FALSE])
  alternative <- ratio_check(counts, depth, keep, pc)
  corr <- cor(expr)
  dissimilarity <- as.dist(1 - corr)
  tree <- hclust(dissimilarity, method = "average")
  med <- vapply(seq_len(ncol(expr)), function(i) median(corr[-i, i]), numeric(1))
  detected <- colSums(counts > 0)
  top_share <- apply(counts, 2, function(x) sum(head(sort(x, decreasing = TRUE), 10))) / depth
  qc <- data.frame(id = info$id, group = info$group, training = info$training,
                   depth = depth, detected = detected, cpm_ge_one = colSums(cpm >= 1),
                   top10_fraction = top_share, median_r = med, pc$scores,
                   depth_z = robust_score(log2(depth)), detection_z = robust_score(detected),
                   concentration_z = robust_score(top_share), similarity_z = robust_score(med),
                   row.names = NULL)
  flags <- cbind(depth = abs(qc$depth_z) > 3, detection = qc$detection_z < -3,
                 concentration = qc$concentration_z > 3, similarity = qc$similarity_z < -3)
  qc$review <- apply(flags, 1, function(f) paste(colnames(flags)[f], collapse = " / "))
  qc$cluster_order <- match(seq_len(nrow(qc)), tree$order)
  qc$variable_PC1 <- variable_pc$scores[, 1]
  qc$variable_PC2 <- variable_pc$scores[, 2]
  qc$ratio_depth <- if (is.null(alternative)) NA_real_ else alternative$effective
  qc$ratio_PC1 <- if (is.null(alternative)) NA_real_ else alternative$alt$scores[, 1]
  qc$ratio_PC2 <- if (is.null(alternative)) NA_real_ else alternative$alt$scores[, 2]
  # Summarise observed separation by identifier family without testing independence.
  pc1 <- qc$PC1
  explained <- if (length(unique(info$group)) > 1L) {
    sum((ave(pc1, info$group) - mean(pc1))^2) / sum((pc1 - mean(pc1))^2)
  } else NA_real_
  summary <- data.frame(libraries = ncol(counts), min_libraries = minimum,
                        genes = sum(keep), pc1 = pc$variance[1], pc2 = pc$variance[2],
                        depth_pc1_rho = rank_rho(depth, pc1),
                        concentration_pc1_rho = rank_rho(top_share, pc1),
                        detection_pc1_rho = rank_rho(detected, pc1),
                        ratio_concentration_rho = if (is.null(alternative)) NA_real_ else
                          rank_rho(top_share, qc$ratio_PC1),
                        family_pc1_fraction = explained,
                        median_pair_r = median(corr[lower.tri(corr)]),
                        common_genes = sum(rowSums(counts > 0) == ncol(counts)),
                        ratio_pc1 = if (is.null(alternative)) NA_real_ else alternative$alt$variance[1],
                        ratio_pc2 = if (is.null(alternative)) NA_real_ else alternative$alt$variance[2],
                        ratio_distance_rho = if (is.null(alternative)) NA_real_ else alternative$rho,
                        variable_genes = length(top), variable_pc1 = variable_pc$variance[1],
                        variable_pc2 = variable_pc$variance[2],
                        pc_distance_rho = rank_rho(as.numeric(dist(pc$scores)),
                                                   as.numeric(dist(variable_pc$scores))),
                        review = sum(nzchar(qc$review)))
  list(qc = qc, summary = summary, correlation = corr, tree = tree,
       spectrum = data.frame(component = seq_along(pc$variance), fraction = pc$variance,
                             variable_fraction = variable_pc$variance),
       genes = data.frame(gene = rownames(expr), log_cpm_variance = variance,
                          top_variable = seq_len(nrow(expr)) %in% top))
}

# The small Stage 2 fixture has only five genes. Use a separate invented
# count panel here so both composition and subset sensitivity are visible.
synthetic_panel <- function() {
  set.seed(301)
  keys <- c(paste0("ExampleA_", 1:4), paste0("ExampleB_", 1:8))
  counts <- matrix(rpois(720 * 12, lambda = exp(seq(0, 6, length.out = 720))), 720,
                   dimnames = list(sprintf("feature%04d", 1:720), keys))
  counts[301:450, 1:4] <- counts[301:450, 1:4] * 5
  counts[601:710, c(3, 6, 8, 9)] <- counts[601:710, c(3, 6, 8, 9)] * 3
  counts[1:8, 1] <- 20000
  counts[, 1:4] <- counts[, 1:4] * 3
  list(counts = counts, training_keys = keys[c(1, 3, 5:10)],
       metadata = data.frame(sample = keys[5:12], rna = "Yes", wgd = ""))
}

transcriptome <- function(counts, training_keys, metadata, out, synthetic) {
  links <- reconcile_samples(colnames(counts), training_keys, metadata)
  info <- links[!is.na(links$id), ]
  info$group <- if (synthetic) sub("_.*", "", info$key) else ifelse(grepl("^PR", info$key), "PR",
                           ifelse(grepl("^WTSI-OESO_", info$key), "WTSI", "Other"))
  linked <- which(info$rna == "Yes")
  selected <- which(info$training)
  sets <- list(all = seq_len(ncol(counts)), training = selected,
               rna_marked = linked, overlap = intersect(selected, linked))
  if (!synthetic) {
    require_valid(identical(lengths(sets), c(all = 49L, training = 25L,
                    rna_marked = 23L, overlap = 19L)), "Unexpected sample overlap")
  }
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  write_table(links, file.path(out, "sample_crosswalk.csv"))
  cohorts <- lapply(sets, function(i) qc_cohort(counts[, i, drop = FALSE], info[i, ]))
  for (label in names(cohorts)) {
    obj <- cohorts[[label]]
    path <- file.path(out, label)
    dir.create(path, showWarnings = FALSE)
    for (item in c("qc", "spectrum", "genes")) {
      write_table(obj[[item]], file.path(path, paste0(item, ".csv")))
    }
    mat <- obj$correlation
    write_table(data.frame(id = rownames(mat), mat), file.path(path, "correlation.csv"))
    tree <- obj$tree
    write_table(data.frame(left = tree$merge[, 1], right = tree$merge[, 2],
                           height = tree$height), file.path(path, "merges.csv"))
  }
  summary <- do.call(rbind, lapply(cohorts, function(z) z$summary))
  write_table(data.frame(cohort = names(cohorts), summary), file.path(out, "cohorts.csv"))
  render_explorer(cohorts, out, synthetic)
  message(sprintf("Stage 3: %d libraries, %d views. See transcriptome/index.html.",
                  ncol(counts), length(cohorts)))
  invisible(cohorts)
}
