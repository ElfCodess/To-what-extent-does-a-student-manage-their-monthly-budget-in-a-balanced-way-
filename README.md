# To what extent does a student manage their monthly budget in a balanced way?

A console project for an Introduction to Algorithms assignment, implemented in **C#** and **R**. It calculates a **budget management score** (0-100) that shows how balanced a student's monthly spending is. An alternative score (v2) and batch scoring with charts in R are also included.

## How the score works (v1, original)

The score combines two equally weighted criteria, each worth at most 50 points:

1. **Essential expense ratio:** the share of essential expenses (rent, bills, transport, basic food) in total spending.
2. **Remaining budget ratio:** the share of the initial budget that is left unspent.

```
score = (essentialExpense / totalExpense) x 50 + ((budget - totalExpense) / budget) x 50
```

| Score range | Evaluation |
|-------------|---------------|
| 0 - 29.99   | Poor |
| 30 - 44.99  | Below average |
| 45 - 49.99  | Average |
| 50 - 64.99  | Above average |
| 65 - 69.99  | Good |
| 70 - 100    | Very good |

The thresholds are classification criteria developed for this assignment. They are not scientifically validated financial standards.

## Valid inputs and assumptions

- `budget` must be greater than 0.
- `0 <= essentialExpense <= totalExpense <= budget`. Spending above the budget is invalid in this model.
- All amounts are for the same month, in Turkish Lira (TRY). Decimals are accepted (`1500.50` or `1500,50`).
- If `totalExpense` is 0, the first ratio would divide by zero, so this case is handled separately and the score is 100.

## Features

- Input validation with a clear message for the broken rule; the program asks again instead of crashing.
- Score breakdown: essential expense points and remaining budget points, each out of 50, with short comments.
- Next-level advice: with essential expenses kept fixed, it estimates how much optional spending must be cut to reach the next evaluation level.
- Option to run another calculation without restarting.
- Money values use `decimal` instead of `double`.
- An alternative score (v2) is printed below the original score (see below).

## Pseudocode

```
START
  READ budget, essentialExpense, totalExpense
  IF invalid input THEN
      PRINT reason, ask again
  ELSE IF totalExpense = 0 THEN
      score <- 100
  ELSE
      remainingMoney <- budget - totalExpense
      equation1 <- (essentialExpense / totalExpense) x 50
      equation2 <- (remainingMoney / budget) x 50
      score <- equation1 + equation2
  DETERMINE evaluation from score thresholds
  PRINT score breakdown and evaluation
  PRINT how much optional spending to cut for the next level
END
```

## Example run

```
Enter your monthly budget (TRY): 10000
Enter your essential expenses (TRY): 4000
Enter your total expenses (TRY): 8000

--- Result ---
Essential expense points : 25.00 / 50
Remaining budget points  : 10.00 / 50
Total score              : 35.00 / 100
Evaluation               : Below average
Comment: 50% of your spending consists of essential expenses.
Comment: You spent 80% of your budget; the small remainder lowers the score.

To reach the next level (Average, at least 45 points), reduce your optional spending by about 1,156 TRY.
```

## C# and R versions

The same algorithm is implemented in two languages. Both versions use the same formulas, thresholds, validation rules, and output, and give identical results for the same inputs.

| File | Language | Run with |
|------|----------|----------|
| `project.cs` | C# | Create a .NET console project, replace its code with `project.cs`, then run `dotnet run` |
| `project.R` | R | `Rscript project.R` (or `source("project.R")` in an R session) |

## Alternative score (v2)

Besides the original score (v1), both programs print a second score based on the 50/30/20 rule of thumb. Shares are measured against the budget: needs (essential expenses) up to 50%, wants (optional expenses) up to 30%, savings at least 20%. These are common personal-finance guidelines, not scientifically validated standards. The weights (40/30/30) and the evenly spaced levels were chosen by the author for this project and are not based on research; they can be changed in the constants at the top of `project.cs` and `project.R`.

| Component | Full points when | Points |
|-----------|------------------|--------|
| Savings   | unspent money is at least 20% of the budget | 40 |
| Needs     | essential expenses are at most 50% of the budget | 30 |
| Wants     | optional expenses are at most 30% of the budget | 30 |

Points decrease linearly outside these limits. The v2 levels are evenly spaced: Poor (< 20), Below average (< 40), Average (< 60), Good (< 80), Very good (80+). Because v2 does not divide by total spending, it has no jump near zero spending.

Neither score is the "right" one; they measure balance in two different ways, and the project keeps both so they can be compared. The two scores can differ a lot, because v1 weighs the essential share of *spending* heavily while v2 looks at every share of the *budget*. For example, with a budget of 10,000 TRY, 4,000 TRY essential and 8,000 TRY total spending, v1 gives 35.00 and v2 gives 95.71.

```
--- Alternative score (v2: 50/30/20 rule) ---
Savings points (target 20% of budget)   : 40.00 / 40
Needs points (limit 50% of budget)      : 30.00 / 30
Wants points (limit 30% of budget)      : 25.71 / 30
Total score (v2)                        : 95.71 / 100
Evaluation (v2)                         : Very good
```

## Batch scoring in R

`batch_scores.R` scores every row of a CSV file (`student, month, budget, essential, total`) with both models, saves `scores.csv`, and draws `scores_plot.png`. It reuses the functions of `project.R`, so both files must be in the same folder.

```
Rscript batch_scores.R               # uses students.csv
Rscript batch_scores.R my_data.csv   # uses your own file
```

Invalid rows are not scored; they are listed with an error message in the `error` column.

`students.csv` is **fictional sample data** made up to demonstrate the script (it is not real student data). It contains one invalid row on purpose. The chart below was drawn from it. The generated file `scores.csv` is not stored in the repository; it is created when you run the script.

![Score chart](scores_plot.png)

## Tests

The `tests/` folder contains two kinds of tests.

**1. Unit tests (R).** `tests/cases.csv` lists 23 input cases (typical, edge, and exact-threshold cases) with the expected v1 and v2 scores and levels. The expected values were computed independently of the program code, in Python with exact `Decimal` arithmetic. The R script checks both scores and levels, and that invalid inputs are rejected.

```
Rscript tests/run_tests.R
```

**2. Output comparison (C# and R).** `tests/inputs.txt` is a scripted session (31 calculations, including invalid inputs and different number formats) and `tests/expected_output.txt` is the full expected output. Both programs must produce exactly this output. Run from the repository root:

```
Rscript project.R < tests/inputs.txt | diff - tests/expected_output.txt
dotnet run < tests/inputs.txt | diff - tests/expected_output.txt
```

No output from `diff` means the program matches. `expected_output.txt` was generated by the program itself and is identical for C# and R, so it is a regression test (it detects changes), not an independent proof of correctness; the unit tests above provide the independent check.

## Limitations

The scores are simple educational models, not a complete picture of a student's finances. Known limitations (v2 addresses the ones marked "v1 only", and also judges the size of essential expenses):

- **"Balanced" is approximated by two ratios.** The model rewards a high share of essential expenses and a high share of unspent budget. It does not consider savings goals, income stability, or one-off costs.
- **Spending everything on essentials still scores 50.** For example, with a budget of 10,000 TRY and 10,000 TRY of essential expenses, the score is 50 ("Above average"), even though nothing is left over.
- **Optional spending is always penalized.** Reasonable leisure spending lowers the essential expense ratio, although some of it is normal in a balanced budget.
- **Discontinuity at zero spending (v1 only).** If `totalExpense` is 0, the score is set to 100 to avoid division by zero. Spending just 1 TRY on a non-essential item gives a score of about 50, so the score jumps sharply between these two cases.
- **Essential expenses are not judged by size.** A student with very high rent can get a good essential ratio without necessarily managing the budget well.
- **Thresholds are not evenly spaced (v1 only).** The "Average" (45-49.99) and "Good" (65-69.99) bands are narrow, while "Above average" (50-64.99) is wide. The ranges were chosen for this assignment and are not based on research.
- **Single-month view.** Each calculation covers one month; trends over time are not analyzed.

## Possible future improvements

- Spending categories (rent, bills, food, entertainment, subscriptions).
- Saving results month by month inside the C# program (the R batch script already scores multiple months).
- Unit tests for edge cases (zero spending, spending equal to budget).
