options(warn = 2)
source("R/workflow.R")
reconstruct(demo_files(), file.path("results", "demo"), demo_expected)
message("Synthetic demonstration complete. Open results/demo/biology/index.html or results/demo/transcriptome/index.html.")
