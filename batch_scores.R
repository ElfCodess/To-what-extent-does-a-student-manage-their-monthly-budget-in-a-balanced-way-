# Batch scoring and charts (R)
# Reads students.csv, scores every row with both models from project.R,
# writes scores.csv and draws scores_plot.png.
#
# Input columns: student, month, budget, essential, total
# Run with:  Rscript batch_scores.R [input.csv]

# Reuse the functions of project.R without starting the interactive program
BUDGET_NO_MAIN <- TRUE
script_dir <- tryCatch(dirname(normalizePath(sys.frame(1)$ofile)), error = function(e) {
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", args[grep("^--file=", args)])
  if (length(f) > 0) dirname(normalizePath(f)) else getwd()
})
source(file.path(script_dir, "project.R"))

args <- commandArgs(trailingOnly = TRUE)
input_file <- if (length(args) >= 1) args[1] else file.path(script_dir, "students.csv")
data <- read.csv(input_file, stringsAsFactors = FALSE)

required <- c("student", "month", "budget", "essential", "total")
missing_cols <- setdiff(required, names(data))
if (length(missing_cols) > 0) {
  stop("Missing columns in ", input_file, ": ", paste(missing_cols, collapse = ", "))
}

# Score one row; invalid rows get NA values and an error message
score_row <- function(budget, essential, total) {
  error <- validate_input(budget, essential, total)
  if (!is.null(error)) {
    return(data.frame(score_v1 = NA_real_, level_v1 = NA_character_,
                      score_v2 = NA_real_, level_v2 = NA_character_,
                      error = error, stringsAsFactors = FALSE))
  }
  v1 <- calculate_score(budget, essential, total)
  v2 <- calculate_score_v2(budget, essential, total)
  data.frame(score_v1 = v1$score, level_v1 = evaluate(v1$score),
             score_v2 = v2$score, level_v2 = evaluate_v2(v2$score),
             error = "", stringsAsFactors = FALSE)
}

scored <- do.call(rbind, Map(score_row, data$budget, data$essential, data$total))
result <- cbind(data, scored)
result$score_v1 <- round(result$score_v1, 2)
result$score_v2 <- round(result$score_v2, 2)

out_csv <- file.path(dirname(normalizePath(input_file)), "scores.csv")
write.csv(result, out_csv, row.names = FALSE)
cat("Scored", nrow(result), "rows;", sum(result$error != ""), "invalid.\n")
cat("Saved:", out_csv, "\n\n")

# Per-student summary (valid rows only)
valid <- result[result$error == "", ]
summary_tbl <- aggregate(cbind(score_v1, score_v2) ~ student, data = valid, FUN = mean)
summary_tbl$score_v1 <- round(summary_tbl$score_v1, 2)
summary_tbl$score_v2 <- round(summary_tbl$score_v2, 2)
names(summary_tbl) <- c("student", "mean_score_v1", "mean_score_v2")
print(summary_tbl, row.names = FALSE)

# ---- Charts (base R graphics, no extra packages needed) ----
out_png <- file.path(dirname(normalizePath(input_file)), "scores_plot.png")
png(out_png, width = 1400, height = 600, res = 130)
op <- par(mfrow = c(1, 2), mar = c(4.5, 4.5, 3.5, 1))

# Left: mean score per student, v1 vs v2
bars <- t(as.matrix(summary_tbl[, c("mean_score_v1", "mean_score_v2")]))
colnames(bars) <- summary_tbl$student
bp <- barplot(bars, beside = TRUE, ylim = c(0, 125), col = c("#4C78A8", "#F58518"),
              ylab = "Mean score (0-100)", main = "Mean score per student")
text(bp, bars + 4, labels = sprintf("%.1f", bars), cex = 0.75)
legend("top", legend = c("v1 (original)", "v2 (50/30/20)"),
       fill = c("#4C78A8", "#F58518"), bty = "n", cex = 0.8, horiz = TRUE)

# Right: monthly score trend per student, solid = v1, dashed = v2 (invalid months are gaps)
students <- unique(result$student)
months <- sort(unique(result$month))
cols <- c("#4C78A8", "#E45756", "#54A24B", "#B279A2", "#9D755D", "#72B7B2")
plot(NA, xlim = c(1, length(months)), ylim = c(0, 115), xaxt = "n",
     xlab = "Month", ylab = "Score (0-100)", main = "Monthly score trend")
axis(1, at = seq_along(months), labels = months, cex.axis = 0.7, las = 2)
for (i in seq_along(students)) {
  rows <- result[result$student == students[i], ]
  rows <- rows[order(rows$month), ]
  col_i <- cols[(i - 1) %% length(cols) + 1]
  lines(match(rows$month, months), rows$score_v1, type = "o", pch = 16, col = col_i, lwd = 2)
  lines(match(rows$month, months), rows$score_v2, type = "o", pch = 1, col = col_i, lwd = 2, lty = 2)
}
legend("top", legend = students, col = cols[seq_along(students)],
       lwd = 2, pch = 16, bty = "n", cex = 0.8, horiz = TRUE)
legend("bottomright", legend = c("v1 (solid)", "v2 (dashed)"), lty = c(1, 2),
       lwd = 2, bty = "n", cex = 0.8)

par(op)
dev.off()
cat("\nSaved:", out_png, "\n")
