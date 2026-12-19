demo_annotations <- function(ids) {
  symbol <- sprintf("Demo%03d", seq_along(ids))
  mapping <- data.frame(gene = ids, symbol = symbol, group = "protein-coding gene",
                        previous = "")
  mapping$group[301:302] <- "non-coding RNA"
  export <- data.frame(gene = ids[301:322], symbol = symbol[301:322],
                       biotype = c(rep("LncRNA", 2), rep("Protein coding", 20)),
                       log2FoldChange = rep(c(-1, 1), 11) * seq(0.4, 2.5, length.out = 22),
                       padj = seq(0.001, 0.009, length.out = 22))
  sets <- list(301:312, seq(310, 410, 2), 500:650, seq(2, 720, 3), seq(1, 720, 3), 1:720)
  lines <- vapply(seq_along(sets), function(i) {
    paste(c(sprintf("Fictional set %d (GO:%07d)", i, i), "", symbol[sets[[i]]]), collapse = "\t")
  }, "")
  list(mapping = mapping, export = export, library = term_index(lines))
}

map_background <- function(counts, mapping, library, archive, stage3) {
  unique_ids(mapping$gene, "Mapping IDs")
  unique_ids(mapping$symbol, "Mapping symbols")
  gene <- rownames(counts)
  m <- match(gene, mapping$gene)
  a <- match(gene, archive$gene)
  symbol <- mapping$symbol[m]
  direction <- ifelse(is.na(a), "", ifelse(archive$log2FoldChange[a] > 0, "positive",
                      ifelse(archive$log2FoldChange[a] < 0, "negative", "zero")))
  data.frame(gene = gene, symbol = symbol, protein = !is.na(m) &
               mapping$group[m] == "protein-coding gene", in_library = symbol %in% library$member,
             five = rowSums(counts) >= 5, stage3 = gene %in% stage3,
             exported = !is.na(a), exported_coding = !is.na(a) & archive$biotype[a] == "Protein coding",
             direction = direction)
}

# Cohort membership and effective depths come from the Stage 3 run.
profile_candidates <- function(counts, genes, qc) {
  j <- match(qc$id, sprintf("L%02d", seq_len(ncol(counts))))
  require_valid(!anyNA(j) && !anyDuplicated(j) && all(colSums(counts[, j, drop = FALSE]) == qc$depth),
                "Library alignment mismatch")
  raw <- counts[genes, j, drop = FALSE]
  cpm <- sweep(raw, 2, qc$depth / 1e6, "/")
  ratio <- sweep(raw, 2, qc$ratio_depth / 1e6, "/")
  total <- rowSums(cpm)
  share <- function(x) if (sum(x) == 0) NA_real_ else max(x) / sum(x)
  summary <- data.frame(gene = genes, libraries = ncol(raw), detected = rowSums(raw > 0),
                        cpm_ge_one = rowSums(cpm >= 1), median_cpm = apply(cpm, 1, median),
                        maximum_cpm = apply(cpm, 1, max), largest_share = apply(cpm, 1, share),
                        ratio_largest_share = apply(ratio, 1, share),
                        peak = ifelse(total > 0, qc$id[max.col(cpm, ties.method = "first")], ""))
  observations <- data.frame(gene = rep(genes, each = ncol(raw)),
                             id = rep(qc$id, length(genes)), count = as.vector(t(raw)),
                             cpm = as.vector(t(cpm)), ratio_cpm = as.vector(t(ratio)))
  list(summary = summary, observations = observations)
}

investigate <- function(counts, cohorts, archive, ranked, inputs, out, synthetic) {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  if (synthetic) {
    demo <- demo_annotations(rownames(counts))
    mapping <- demo$mapping
    library <- demo$library
    archive <- ranked <- demo$export
    watch <- c("Demo303", "Demo304", "Demo501")
    focus <- library$terms$id[1:2]
  } else {
    mapping <- read_table(file.path(inputs, "mapping.csv"))
    library <- term_index(readLines(file.path(inputs, "library.gmt"), warn = FALSE))
    require_valid(nrow(library$terms) == 5407, "Unexpected library size")
    watch <- c("CDKN1A", "DACT1", "FHL1", "CFAP54", "CFAP61", "DNAAF1", "SPART", "CD40")
    focus <- c("GO:1902807", "GO:0003341")
  }
  universe <- map_background(counts, mapping, library, archive, cohorts$all$genes$gene)
  write_table(universe, file.path(out, "background.csv"))
  results <- functional_tests(universe, library, out)
  require_valid(all(focus %in% library$terms$id), "Missing focus terms")
  focused <- do.call(rbind, lapply(names(results), function(nm) {
    x <- results[[nm]]
    data.frame(analysis = nm, x[x$id %in% focus, ])
  }))
  write_table(focused, file.path(out, "focus_terms.csv"))
  targets <- universe$gene[match(watch, universe$symbol)]
  require_valid(!anyNA(targets), "Missing candidate gene")
  genes <- union(targets, archive$gene)
  i <- match(genes, universe$gene)
  a <- match(genes, archive$gene)
  u <- universe[i, ]
  source_symbol <- archive$symbol[a]
  csv_symbol <- ranked$symbol[match(genes, ranked$gene)]
  labels <- ifelse(!is.na(u$symbol), u$symbol, genes)
  unique_ids(labels, "Display identifiers")
  ids <- match(genes, mapping$gene)
  details <- data.frame(gene = genes, label = labels, hgnc = u$symbol,
                        previous = mapping$previous[ids], archived_symbol = source_symbol,
                        csv_symbol = csv_symbol, in_export = u$exported,
                        biotype = archive$biotype[a], watch = genes %in% targets,
                        archived_lfc = archive$log2FoldChange[a], archived_padj = archive$padj[a],
                        primary = u$exported_coding & u$protein & u$five & u$in_library)
  write_table(details, file.path(out, "candidates.csv"))
  profiles <- lapply(cohorts, function(obj) profile_candidates(counts, genes, obj$qc))
  for (name in c("summary", "observations")) {
    rows <- do.call(rbind, lapply(names(profiles), function(nm) {
      data.frame(cohort = nm, profiles[[nm]][[name]])
    }))
    write_table(rows, file.path(out, paste0(name, ".csv")))
  }
  render_biology(details, profiles, results, focus, out, synthetic)
  message(sprintf("Stage 4: %d candidates, %d primary genes, %d terms, %d below BH 0.05.",
                  nrow(details), sum(details$primary), nrow(results$primary),
                  sum(results$primary$bh < 0.05)))
  invisible(results)
}
