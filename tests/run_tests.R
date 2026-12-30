# Unit tests for project.R
# Compares v1 and v2 scores and levels with the expected values in cases.csv.
# The expected values were computed independently (Python, exact Decimal arithmetic).
#
# Run with:  Rscript tests/run_tests.R

BUDGET_NO_MAIN <- TRUE
args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
tests_dir <- if (length(file_arg) > 0) dirname(normalizePath(file_arg)) else getwd()
source(file.path(dirname(tests_dir), "project.R"))

cases <- read.csv(file.path(tests_dir, "cases.csv"), stringsAsFactors = FALSE)
failures <- 0

check <- function(label, actual, expected) {
  if (actual != expected) {
    failures <<- failures + 1
    cat("FAIL:", label, "- expected", expected, "but got", actual, "\n")
  }
}

for (i in seq_len(nrow(cases))) {
  b <- cases$budget[i]; e <- cases$essential[i]; t <- cases$total[i]
  name <- sprintf("[%s] budget=%s essential=%s total=%s", cases$description[i], b, e, t)

  check(paste(name, "valid input"), is.null(validate_input(b, e, t)), TRUE)

  r1 <- calculate_score(b, e, t)
  check(paste(name, "v1 score"), fmt(r1$score, 2), sprintf("%.2f", cases$v1_score[i]))
  check(paste(name, "v1 level"), evaluate(r1$score), cases$v1_level[i])

  r2 <- calculate_score_v2(b, e, t)
  check(paste(name, "v2 score"), fmt(r2$score, 2), sprintf("%.2f", cases$v2_score[i]))
  check(paste(name, "v2 level"), evaluate_v2(r2$score), cases$v2_level[i])
}

# Invalid inputs must be rejected with a message
invalid <- list(c(0, 0, 0), c(-5, 0, 0), c(1000, -1, 0), c(1000, 0, -1),
                c(1000, 600, 500), c(1000, 500, 1500))
for (x in invalid) {
  check(paste("invalid input", paste(x, collapse = "/")),
        is.null(validate_input(x[1], x[2], x[3])), FALSE)
}

total <- nrow(cases) * 5 + length(invalid)
if (failures == 0) {
  cat("All", total, "checks passed.\n")
} else {
  cat(failures, "of", total, "checks failed.\n")
  quit(status = 1)
}
