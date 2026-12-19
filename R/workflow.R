for (module in c("validation", "copy_number", "expression", "ranked",
                 "transcriptome", "explorer", "enrichment", "biology", "biology_report")) {
  source(file.path("R", paste0(module, ".R")))
}

reconstruct <- function(files, out, expected, synthetic = TRUE, biology = synthetic) {
  counts <- read_expression(files$counts)
  fpkm <- read_expression(files$fpkm, counts = FALSE)
  training <- read_expression(files$training)
  mapping <- validate_expression(counts, fpkm, training)
  ranked <- read_ranked(files$ranked)
  annotated <- read_ranked(files$annotations, TRUE)
  coding <- read_ranked(files$coding, TRUE)
  metrics <- c(genes = nrow(counts), libraries = ncol(counts),
               duplicate_libraries = sum(duplicated(t(counts))),
               min_depth = min(colSums(counts)), max_depth = max(colSums(counts)),
               total_at_least_five = sum(rowSums(counts) >= 5),
               fpkm_samples = ncol(fpkm), training_genes = nrow(training),
               matched_cells = length(training), metadata_summary(files$metadata),
               validate_ranked(ranked, annotated, coding, counts, training))
  profiles <- list()
  for (id in names(files$profiles)) {
    p <- read_profile(files$profiles[[id]])
    profiles[[id]] <- p$segments
    stats <- c(probes = p$raw, autosomal = p$autosomal, segments = nrow(p$segments))
    names(stats) <- paste(id, names(stats), sep = "_")
    metrics <- c(metrics, stats)
  }
  error <- compare_segments(profiles$benchmark, files$segments)
  metrics <- c(metrics, verified_segments = nrow(profiles$benchmark))
  assert_metrics(metrics, expected)

  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  for (id in names(profiles)) {
    write_table(profiles[[id]], file.path(out, paste0(id, "_segments.csv")))
  }
  write_table(mapping, file.path(out, "expression_matches.csv"))
  write_table(data.frame(key = colnames(counts), total = colSums(counts),
                         detected = colSums(counts > 0)), file.path(out, "libraries.csv"))
  write_table(annotated[annotated$biotype == "Protein coding", ],
              file.path(out, "coding_subset.csv"))
  write_table(data.frame(metric = names(metrics), value = unname(metrics)),
              file.path(out, "validation.csv"))
  panel <- if (synthetic) synthetic_panel() else {
    list(counts = counts, training_keys = colnames(training), metadata = read_table(files$metadata))
  }
  cohorts <- transcriptome(panel$counts, panel$training_keys, panel$metadata,
                           file.path(out, "transcriptome"), synthetic)
  if (biology) {
    investigate(panel$counts, cohorts, annotated, ranked, dirname(files$metadata),
                file.path(out, "biology"), synthetic)
  }
  writeLines(capture.output(sessionInfo()), file.path(out, "session.txt"))
  message(sprintf("Validated %d libraries, %d training values, %d benchmark segments (max absolute mean error %.3g).",
                  ncol(counts), length(training), nrow(profiles$benchmark), error))
  invisible(metrics)
}

demo_files <- function() {
  path <- function(name) file.path("data", "synthetic", name)
  list(counts = path("counts.csv"), fpkm = path("fpkm.csv"),
       training = path("training.csv"), metadata = path("metadata.csv"),
       ranked = path("ranked.csv"), annotations = path("annotations.csv"),
       coding = path("coding.csv"), segments = path("segments.csv"),
       profiles = list(benchmark = path("profile.tsv")))
}

demo_expected <- c(genes = 5, libraries = 3, total_at_least_five = 4,
                   fpkm_samples = 2, training_genes = 2, matched_cells = 4,
                   metadata_rows = 3, wgd_yes = 1, wgd_no = 1, wgd_unknown = 1,
                   exported = 3, below_001 = 2, coding = 2, benchmark_probes = 8,
                   benchmark_autosomal = 6, verified_segments = 4)

archive_expected <- c(genes = 60623, libraries = 49, duplicate_libraries = 0,
                      min_depth = 20925595, max_depth = 229863796,
                      total_at_least_five = 43393, fpkm_samples = 25,
                      training_genes = 41, matched_cells = 1025,
                      metadata_rows = 37, rna_marked = 23, wgd_yes = 4,
                      wgd_no = 5, wgd_unknown = 1, wgd_blank = 13,
                      exported = 60, below_001 = 60, coding = 46, lncrna = 8,
                      pseudogene = 6, coding_positive = 24, coding_negative = 22,
                      additional_probes = 2233132, additional_autosomal = 2223950,
                      additional_segments = 378, benchmark_probes = 2196310,
                      benchmark_autosomal = 2187879, verified_segments = 2735)
