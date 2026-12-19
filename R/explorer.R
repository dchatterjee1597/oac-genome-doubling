# Only generated display IDs, controlled labels and numeric values enter the HTML.
# Keep original sample keys and workbook values in the local crosswalk.
js_value <- function(x) {
  if (is.na(x)) return("null")
  if (is.numeric(x)) return(sprintf("%.12g", x))
  require_valid(grepl("^[a-zA-Z0-9_ /]*$", x), "Unsafe chart label")
  paste0('"', x, '"')
}

js_record <- function(x) {
  values <- vapply(x, js_value, character(1))
  paste0("{", paste0(names(x), ":", values, collapse = ","), "}")
}

chart_data <- function(obj) {
  fields <- c("id", "group", "depth", "detected", "median_r", "top10_fraction",
              "review", "cluster_order", "PC1", "PC2", "variable_PC1", "variable_PC2",
              "ratio_PC1", "ratio_PC2")
  rows <- vapply(seq_len(nrow(obj$qc)), function(i) js_record(obj$qc[i, fields]), character(1))
  array <- function(m) {
    records <- apply(m, 1, function(r) paste(sprintf("%.10g", r), collapse = ","))
    paste0("[[", paste(records, collapse = "],["), "]]")
  }
  paste0("{summary:", js_record(obj$summary), ",rows:[", paste(rows, collapse = ","),
         "],cor:", array(obj$correlation), ",merges:",
         array(cbind(obj$tree$merge, obj$tree$height)), "}")
}

render_explorer <- function(cohorts, out, synthetic) {
  data <- vapply(cohorts, chart_data, character(1))
  template <- readLines("scripts/explorer.html", warn = FALSE)
  template <- sub("@@DATA@@", paste0("{", paste0(names(data), ":", data, collapse = ","), "}"),
                  template, fixed = TRUE)
  template <- sub("@@MODE@@", if (synthetic) "Synthetic example" else "Private analysis",
                  template, fixed = TRUE)
  writeLines(template, file.path(out, "index.html"), useBytes = TRUE)
}
