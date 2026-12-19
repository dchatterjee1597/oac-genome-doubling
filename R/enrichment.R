# Keep the full test family, even terms with no overlap or no eligible members.
term_index <- function(lines) {
  pieces <- strsplit(lines, "\t", fixed = TRUE)
  require_valid(length(pieces) > 0 && all(lengths(pieces) >= 3), "Malformed GMT")
  labels <- vapply(pieces, function(x) x[1], character(1))
  require_valid(all(grepl(" [(]GO:[0-9]{7}[)]$", labels)), "Invalid GO label")
  ids <- substr(labels, nchar(labels) - 10, nchar(labels) - 1)
  unique_ids(ids, "GO IDs")
  sets <- lapply(pieces, function(x) unique(x[-c(1, 2)]))
  members <- unlist(sets, use.names = FALSE)
  require_valid(all(nzchar(members)), "Empty term member")
  list(terms = data.frame(id = ids, term = sub(" [(]GO:[0-9]{7}[)]$", "", labels)),
       member = members, index = rep(seq_along(ids), lengths(sets)))
}

overrepresentation <- function(library, population, selected) {
  unique_ids(population, "Background symbols")
  unique_ids(selected, "Query symbols")
  require_valid(all(selected %in% population), "Query outside background")
  result <- library$terms
  total <- nrow(result)
  eligible <- library$member %in% population
  hit <- library$member %in% selected
  result$background <- length(population)
  result$query <- length(selected)
  result$size <- tabulate(library$index[eligible], nbins = total)
  result$hits <- tabulate(library$index[hit], nbins = total)
  result$expected <- result$size * length(selected) / length(population)
  result$fold <- ifelse(result$size > 0, result$hits / result$expected, NA_real_)
  result$p <- with(result, phyper(hits - 1, size, background - size, query, lower.tail = FALSE))
  result$bh <- p.adjust(result$p, method = "BH")
  result$overlap <- ""
  by_term <- split(library$member[hit], library$index[hit])
  result$overlap[as.integer(names(by_term))] <- vapply(by_term, paste, "", collapse = " ")
  result <- result[order(result$p, result$id), ]
  result$position <- seq_len(total)
  result
}

functional_tests <- function(universe, library, out) {
  # Propagate only exact, unique HGNC mappings. Eligibility is independent of hits.
  coding <- universe$protein & universe$five
  annotated <- coding & universe$in_library
  exported <- universe$exported_coding
  plans <- list(primary = list(annotated, exported),
                positive = list(annotated, exported & universe$direction == "positive"),
                negative = list(annotated, exported & universe$direction == "negative"),
                broader = list(coding, exported),
                stricter = list(annotated & universe$stage3, exported),
                all_export = list(universe$five & universe$in_library, universe$exported))
  results <- lapply(names(plans), function(name) {
    plan <- plans[[name]]
    bg <- plan[[1]]
    query <- bg & plan[[2]]
    require_valid(!anyNA(query), "Missing selection status")
    x <- overrepresentation(library, universe$symbol[bg], universe$symbol[query])
    write_table(x, file.path(out, paste0(name, ".csv")))
    x
  })
  names(results) <- names(plans)
  summary <- do.call(rbind, lapply(names(results), function(name) {
    x <- results[[name]]
    data.frame(analysis = name, population = x$background[1], submitted = sum(plans[[name]][[2]]),
               query = x$query[1], tested = nrow(x), nonzero = sum(x$hits > 0),
               bh_below_005 = sum(x$bh < 0.05), min_bh = min(x$bh))
  }))
  write_table(summary, file.path(out, "families.csv"))
  results
}
