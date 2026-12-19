# Internal entry point. scripts/private.py verifies the archive and reads Excel.
options(warn = 2)
source("R/workflow.R")
args <- commandArgs(trailingOnly = TRUE)
require_valid(length(args) == 5L && args[5] %in% c('biology', 'private') && grepl("^[a-zA-Z0-9_-]+$", args[2]),
              "Use scripts/private.py with the archive root")
raw <- file.path(args[1], "03_data", "raw")
processed <- file.path(args[1], "03_data", "processed")
run <- file.path("results", "private", args[2])
files <- list(
  counts = file.path(raw, "rnaseq_counts", "counts_withPD.csv"),
  fpkm = file.path(processed, "rnaseq_expression", "counts_withPD_fpkm.csv"),
  training = file.path(processed, "rnaseq_expression", "RF_training_data.csv"),
  metadata = file.path(run, "inputs", "metadata.csv"),
  ranked = file.path(processed, "differential_expression", "WGD_DEGs_P_0.01.csv"),
  annotations = file.path(run, "inputs", "annotations.csv"),
  coding = file.path(run, "inputs", "coding.csv"),
  segments = file.path(processed, "copy_number", "data.csv"),
  profiles = list(additional = args[3], benchmark = args[4])
)
reconstruct(files, file.path(run, "outputs"), archive_expected, synthetic = FALSE,
            biology = args[5] == 'biology')
