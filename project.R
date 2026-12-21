# Student Budget Management Score (R version)
# Same algorithm as project.cs
# score = (essentialExpense / totalExpense) * 50 + (remainingMoney / budget) * 50
# Valid input: budget > 0 and 0 <= essentialExpense <= totalExpense <= budget
#
# Run with:  Rscript project.R

# Evaluation thresholds (same ranges as in the README)
thresholds <- c(30, 45, 50, 65, 70)
levels_names <- c("Poor", "Below average", "Average", "Above average", "Good", "Very good")

# Formats a number with fixed decimals, rounding halves away from zero
# (same as C# decimal formatting; plain sprintf can round 34.985 down to 34.98)
fmt <- function(x, digits = 2) {
  scaled <- sign(x) * floor(abs(x) * 10^digits + 0.5 + 1e-8) / 10^digits
  sprintf(paste0("%.", digits, "f"), scaled)
}

# Returns NULL if the input is valid, otherwise a message about the broken rule
validate_input <- function(budget, essentialExpense, totalExpense) {
  if (budget <= 0) return("Budget must be greater than 0.")
  if (essentialExpense < 0) return("Essential expenses cannot be negative.")
  if (totalExpense < 0) return("Total expenses cannot be negative.")
  if (essentialExpense > totalExpense) return("Essential expenses cannot be greater than total expenses.")
  if (totalExpense > budget) return("Total expenses cannot be greater than the budget.")
  NULL
}

# Returns a list with essentialPoints, remainingPoints (each out of 50) and score (out of 100)
calculate_score <- function(budget, essentialExpense, totalExpense) {
  if (totalExpense == 0) {
    # Handled separately to avoid division by zero: full score
    essentialPoints <- 50
    remainingPoints <- 50
  } else {
    remainingMoney <- budget - totalExpense
    essentialPoints <- (essentialExpense / totalExpense) * 50
    remainingPoints <- (remainingMoney / budget) * 50
  }
  # rounding removes tiny floating-point errors at the threshold boundaries
  list(essentialPoints = essentialPoints,
       remainingPoints = remainingPoints,
       score = round(essentialPoints + remainingPoints, 9))
}

evaluate <- function(score) {
  idx <- which(score < thresholds)
  if (length(idx) == 0) levels_names[length(levels_names)] else levels_names[idx[1]]
}

# Reads one line: works in an interactive session and with Rscript
stdin_con <- NULL
read_line <- function(prompt) {
  if (interactive()) {
    return(readline(prompt))
  }
  if (is.null(stdin_con)) stdin_con <<- file("stdin", open = "r")
  cat(prompt)
  line <- readLines(stdin_con, n = 1)
  if (length(line) == 0) quit(save = "no")   # input stream closed: exit
  line
}

# Accepts both comma and dot as decimal separator; asks again on invalid input
read_number <- function(message) {
  repeat {
    text <- gsub(" ", "", trimws(read_line(message)))

    # "1.500,50" -> dots are thousands separators, comma is the decimal separator
    if (grepl(",", text, fixed = TRUE) && grepl(".", text, fixed = TRUE)) {
      text <- gsub(".", "", text, fixed = TRUE)
    }
    text <- gsub(",", ".", text, fixed = TRUE)

    if (grepl("^[+-]?([0-9]+\\.?[0-9]*|\\.[0-9]+)$", text)) {
      return(as.numeric(text))
    }
    cat("  Could not read that as a number. Example: 1500 or 1500.50\n")
  }
}

print_result <- function(budget, essentialExpense, totalExpense, result, evaluation) {
  cat("\n--- Result ---\n")
  cat("Essential expense points : ", fmt(result$essentialPoints, 2), " / 50\n", sep = "")
  cat("Remaining budget points  : ", fmt(result$remainingPoints, 2), " / 50\n", sep = "")
  cat("Total score              : ", fmt(result$score, 2), " / 100\n", sep = "")
  cat("Evaluation               : ", evaluation, "\n", sep = "")

  # Comments on where points were lost
  if (totalExpense == 0) {
    cat("Comment: No spending this month, so the full score was given.\n")
    return(invisible(NULL))
  }

  spentPercent <- (totalExpense / budget) * 100
  essentialPercent <- (essentialExpense / totalExpense) * 100

  if (result$essentialPoints < 25) {
    cat("Comment: Only ", fmt(essentialPercent, 0),
        "% of your spending goes to essential expenses; optional spending dominates.\n", sep = "")
  } else {
    cat("Comment: ", fmt(essentialPercent, 0),
        "% of your spending consists of essential expenses.\n", sep = "")
  }

  if (result$remainingPoints < 25) {
    cat("Comment: You spent ", fmt(spentPercent, 0),
        "% of your budget; the small remainder lowers the score.\n", sep = "")
  } else {
    cat("Comment: You spent ", fmt(spentPercent, 0),
        "% of your budget, leaving a reasonable amount unspent.\n", sep = "")
  }
}

# Keeps essential expenses fixed and reduces optional spending to find
# how much must be cut to reach the next level.
next_level_advice <- function(budget, essentialExpense, totalExpense, score) {
  idx <- which(score < thresholds)
  if (length(idx) == 0) {
    cat("\nCongratulations, you are at the highest level.\n")
    return(invisible(NULL))
  }
  nextIndex <- idx[1]
  targetScore <- thresholds[nextIndex]
  targetLevel <- levels_names[nextIndex + 1]

  # Total spending can be lowered at most down to the essential expenses.
  # The score rises as spending falls, so reducing step by step is enough.
  testedTotal <- totalExpense
  reduced <- 0
  step <- 1
  reached <- FALSE

  while (testedTotal > essentialExpense) {
    cut <- min(step, testedTotal - essentialExpense)
    testedTotal <- testedTotal - cut
    reduced <- reduced + cut

    if (calculate_score(budget, essentialExpense, testedTotal)$score >= targetScore) {
      reached <- TRUE
      break
    }
  }

  cat("\n")
  if (reached) {
    cat("To reach the next level (", targetLevel, ", at least ", fmt(targetScore, 0),
        " points), reduce your optional spending by about ",
        format(ceiling(round(reduced, 9)), big.mark = ",", scientific = FALSE), " TRY.\n", sep = "")
  } else {
    cat("Even if all optional spending were removed, the ", targetLevel,
        " level cannot be reached with these essential expenses; ",
        "the budget looks too small for them.\n", sep = "")
  }
}

main <- function() {
  cat("=== Student Budget Management Score ===\n")

  again <- TRUE
  while (again) {
    # 1) Read input: keeps asking until the values are valid
    repeat {
      budget <- read_number("Enter your monthly budget (TRY): ")
      essentialExpense <- read_number("Enter your essential expenses (TRY): ")
      totalExpense <- read_number("Enter your total expenses (TRY): ")

      error <- validate_input(budget, essentialExpense, totalExpense)
      if (is.null(error)) break

      cat("Invalid input: ", error, "\n", sep = "")
      cat("Please enter the three values again.\n\n")
    }

    # 2) Calculation and evaluation
    result <- calculate_score(budget, essentialExpense, totalExpense)
    evaluation <- evaluate(result$score)

    # 3) Result and score breakdown
    print_result(budget, essentialExpense, totalExpense, result, evaluation)

    # 4) What is needed to reach the next level?
    next_level_advice(budget, essentialExpense, totalExpense, result$score)

    answer <- tolower(trimws(read_line("\nDo you want to run another calculation? (y/n): ")))
    again <- answer %in% c("y", "yes")
    cat("\n")
  }
}

main()
