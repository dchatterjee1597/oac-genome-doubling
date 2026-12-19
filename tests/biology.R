test_biology <- function() {
  lib <- term_index(c("Pair (GO:0000001)\t\tA\tB\tB",
                      "Missing (GO:0000002)\t\tZ",
                      "Single (GO:0000003)\t\tC"))
  res <- overrepresentation(lib, LETTERS[1:5], c("B", "A"))
  check(nrow(res) == 3 && res$hits[1] == 2 && res$size[1] == 2)
  check(all.equal(res$p[1], 1 / choose(5, 2)) == TRUE)
  check(abs(res$bh[1] - 0.3) < 1e-12)
  check(all(res$p[-1] == 1) && is.na(res$fold[res$size == 0]))
  check(all(overrepresentation(lib, LETTERS[1:5], "E")$bh == 1))
  check(all(overrepresentation(lib, LETTERS[1:5], LETTERS[1:5])$p == 1))
  reject(overrepresentation(lib, c("B", "B"), "B"), "unique")
  reject(overrepresentation(lib, c("A", "B"), c("A", "A")), "unique")
  reject(overrepresentation(lib, "A", "B"), "outside background")
  reject(term_index("Bad\t\tA"), "Invalid GO")
  reject(term_index(rep("Term (GO:0000001)\t\tA", 2)), "unique")
  reject(term_index("Term (GO:0000001)"), "Malformed")
  check(!grepl("<", literal("</script>"), fixed = TRUE))
  check(literal(NA_real_) == "null")

  x <- matrix(c(0, 0, 2, 3, 5, 10), ncol = 3, byrow = TRUE,
              dimnames = list(c("a", "b"), c("one", "two", "three")))
  qc <- data.frame(id = c("L03", "L01"), depth = c(12, 3), ratio_depth = c(24, 6))
  p <- profile_candidates(x, c("b", "a"), qc)
  check(identical(p$observations$count, c(10, 3, 2, 0)))
  check(all.equal(p$observations$cpm / 2, p$observations$ratio_cpm) == TRUE)
  check(identical(p$summary$peak, c("L01", "L03")))
  check(p$summary$detected[2] == 1 && p$summary$largest_share[2] == 1)
  x[1, ] <- 0
  qc$depth[1] <- 10
  z <- profile_candidates(x, "a", qc)$summary
  check(is.na(z$largest_share) && z$peak == "" && z$detected == 0)
  reject(profile_candidates(x, "a", transform(qc, depth = 2)), "alignment")

  panel <- synthetic_panel()
  counts <- panel$counts
  a <- demo_annotations(rownames(counts))
  bg <- map_background(counts, a$mapping, a$library, a$export, rownames(counts))
  check(sum(bg$exported_coding) == 20 && sum(bg$exported) == 22)
  bad <- a$mapping
  bad$symbol[2] <- bad$symbol[1]
  reject(map_background(counts, bad, a$library, a$export, rownames(counts)), "unique")
  out <- tempfile("biology-")
  on.exit(unlink(out, recursive = TRUE))
  cohorts <- transcriptome(counts, panel$training_keys, panel$metadata, out, TRUE)
  tests <- investigate(counts, cohorts, NULL, NULL, NULL, out, TRUE)
  check(length(tests) == 6 && all(vapply(tests, nrow, integer(1)) == 6))
  check(tests$primary$query[1] == 20 && tests$all_export$query[1] == 22)
  check(tests$positive$query[1] == 10 && tests$negative$query[1] == 10)
  html <- paste(readLines(file.path(out, "index.html")), collapse = "\n")
  check(!grepl("@@|NaN|Infinity|ExampleA_1", html))
  check(grepl("Synthetic example", html, fixed = TRUE))
  check(nrow(read.csv(file.path(out, "observations.csv"))) == 23 * (12 + 8 + 8 + 6))
}
test_biology()
