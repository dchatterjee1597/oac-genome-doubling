# Transport controlled fields only. Escape HTML delimiters even inside JS strings.
literal <- function(x) {
  if (is.na(x)) return("null")
  if (is.numeric(x)) {
    require_valid(is.finite(x), "Non-finite chart value")
    return(sprintf("%.12g", x))
  }
  require_valid(!grepl("[^ -~]", x), "Unexpected character in report")
  gsub("<", "\\u003c", encodeString(as.character(x), quote = '"'), fixed = TRUE)
}

js_rows <- function(df) {
  values <- lapply(df, function(col) vapply(col, literal, ""))
  inner <- do.call(paste, c(unname(values), sep = ","))
  paste0("[[", paste(inner, collapse = "],["), "]]")
}

render_biology <- function(details, profiles, results, focus, out, synthetic) {
  candidates <- js_rows(details[, c("label", "archived_lfc", "archived_padj", "gene",
                                     "archived_symbol", "primary", "watch")])
  views <- vapply(profiles, function(profile) {
    x <- profile$observations
    js_rows(x[, c("id", "count", "cpm", "ratio_cpm")])
  }, "")
  terms <- vapply(results, function(x) {
    show <- x$hits > 0 | x$id %in% focus | x$position <= 10
    js_rows(x[show, c("id", "term", "position", "size", "hits", "fold", "p", "bh",
                      "overlap", "query", "background")])
  }, "")
  object <- function(x) paste0("{", paste0(names(x), ":", x, collapse = ","), "}")
  payload <- paste0("const genes=", candidates, ", views=", object(views),
                    ", terms=", object(terms), ", focus=[",
                    paste(vapply(focus, literal, ""), collapse = ","), "], total=",
                    nrow(results$primary), ";")
  template <- readLines("scripts/biology.html")
  template[template == "@@DATA@@"] <- payload
  template <- sub("@@MODE@@", if (synthetic) "Synthetic example &middot; fictional terms and effects"
                  else "Private analysis &middot; Enrichr GO Biological Process 2023", template, fixed = TRUE)
  writeLines(template, file.path(out, "index.html"), useBytes = TRUE)
}
