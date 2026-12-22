# To what extent does a student manage their monthly budget in a balanced way?

A C# console project for an Introduction to Algorithms assignment. It calculates a **budget management score** (0-100) that shows how balanced a student's monthly spending is.

## How the score works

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

## How to run

Create a .NET console project, replace its code with `project.cs`, then run:

```
dotnet run
```
## C# and R versions

The same algorithm is implemented in two languages. Both versions use the same formula, thresholds, validation rules, and output, and give identical results for the same inputs.

| File | Language | Run with |
|------|----------|----------|
| `project.cs` | C# | Create a .NET console project, replace its code with `project.cs`, then run `dotnet run` |
| `project.R` | R | `Rscript project.R` (or `source("project.R")` in an R session) |

## Limitations

The score is a simple educational model, not a complete picture of a student's finances. Known limitations:

- **"Balanced" is approximated by two ratios.** The model rewards a high share of essential expenses and a high share of unspent budget. It does not consider savings goals, income stability, or one-off costs.
- **Spending everything on essentials still scores 50.** For example, with a budget of 10,000 TRY and 10,000 TRY of essential expenses, the score is 50 ("Above average"), even though nothing is left over.
- **Optional spending is always penalized.** Reasonable leisure spending lowers the essential expense ratio, although some of it is normal in a balanced budget.
- **Discontinuity at zero spending.** If `totalExpense` is 0, the score is set to 100 to avoid division by zero. Spending just 1 TRY on a non-essential item gives a score of about 50, so the score jumps sharply between these two cases.
- **Essential expenses are not judged by size.** A student with very high rent can get a good essential ratio without necessarily managing the budget well.
- **Thresholds are not evenly spaced.** The "Average" (45-49.99) and "Good" (65-69.99) bands are narrow, while "Above average" (50-64.99) is wide. The ranges were chosen for this assignment and are not based on research.
- **Single-month view.** Each calculation covers one month; trends over time are not analyzed.
  
## Possible future improvements

- Spending categories (rent, bills, food, entertainment, subscriptions).
- Saving results month by month and showing the trend.
- Unit tests for edge cases (zero spending, spending equal to budget).
