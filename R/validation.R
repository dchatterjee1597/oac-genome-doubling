require_valid <- function(ok, message) {
  if (!isTRUE(ok)) stop(message, call. = FALSE)
}

unique_ids <- function(x, label) {
  require_valid(length(x) > 0 && !anyNA(x) && all(nzchar(trimws(x))) &&
                  all(x == trimws(x)) && !anyDuplicated(x),
                paste(label, "must be non-empty, trimmed and unique"))
}

read_table <- function(path) {
  x <- read.csv(path, check.names = FALSE, colClasses = "character",
                na.strings = NULL, fill = FALSE, row.names = NULL)
  require_valid(nrow(x) > 0 && ncol(x) >= 2, "Empty or malformed input table")
  x
}

numbers <- function(x, label, nonnegative = FALSE, whole = FALSE) {
  v <- suppressWarnings(as.numeric(x))
  require_valid(all(is.finite(v)), paste(label, "must be finite numbers"))
  if (nonnegative) require_valid(all(v >= 0), paste(label, "must be nonnegative"))
  if (whole) require_valid(all(v == floor(v)), paste(label, "must be integers"))
  v
}

write_table <- function(x, path) {
  write.csv(x, path, row.names = FALSE, na = "")
}

assert_metrics <- function(metrics, expected) {
  bad <- names(expected)[is.na(metrics[names(expected)]) |
                           metrics[names(expected)] != expected]
  require_valid(!length(bad), paste("Unexpected baseline metrics:", paste(bad, collapse = ", ")))
}
