using System;
using System.Globalization;

// Student Budget Management Score
// score = (essentialExpense / totalExpense) x 50  +  (remainingMoney / budget) x 50
// Valid input: budget > 0 and 0 <= essentialExpense <= totalExpense <= budget
class Program
{
    // Evaluation thresholds (same ranges as in the README)
    static readonly decimal[] Thresholds = { 30m, 45m, 50m, 65m, 70m };
    static readonly string[] Levels =
    {
        "Poor", "Below average", "Average", "Above average", "Good", "Very good"
    };

    // Small class that keeps the calculation result together
    class ScoreResult
    {
        public decimal EssentialPoints;   // out of 50
        public decimal RemainingPoints;   // out of 50
        public decimal Score;             // out of 100
    }

    static void Main()
    {
        CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;

        Console.WriteLine("=== Student Budget Management Score ===");

        bool again = true;
        while (again)
        {
            decimal budget, essentialExpense, totalExpense;

            // 1) Read input: keeps asking until the values are valid
            while (true)
            {
                budget = ReadNumber("Enter your monthly budget (TRY): ");
                essentialExpense = ReadNumber("Enter your essential expenses (TRY): ");
                totalExpense = ReadNumber("Enter your total expenses (TRY): ");

                string error = ValidateInput(budget, essentialExpense, totalExpense);
                if (error == null) break;

                Console.WriteLine("Invalid input: " + error);
                Console.WriteLine("Please enter the three values again.\n");
            }

            // 2) Calculation and evaluation
            ScoreResult result = CalculateScore(budget, essentialExpense, totalExpense);
            string evaluation = Evaluate(result.Score);

            // 3) Result and score breakdown
            PrintResult(budget, essentialExpense, totalExpense, result, evaluation);

            // 4) What is needed to reach the next level?
            NextLevelAdvice(budget, essentialExpense, totalExpense, result.Score);

            Console.Write("\nDo you want to run another calculation? (y/n): ");
            string answer = (Console.ReadLine() ?? "").Trim().ToLower();
            again = answer == "y" || answer == "yes";
            Console.WriteLine();
        }
    }

    // Accepts both comma and dot as decimal separator; asks again on invalid input
    static decimal ReadNumber(string message)
    {
        while (true)
        {
            Console.Write(message);
            string line = Console.ReadLine();
            if (line == null) Environment.Exit(0);   // input stream closed: exit
            string text = line.Trim().Replace(" ", "");

            // "1.500,50" -> dots are thousands separators, comma is the decimal separator
            if (text.Contains(",") && text.Contains("."))
                text = text.Replace(".", "");
            text = text.Replace(",", ".");

            decimal value;
            if (decimal.TryParse(text, NumberStyles.AllowLeadingSign | NumberStyles.AllowDecimalPoint,
                                 CultureInfo.InvariantCulture, out value))
                return value;

            Console.WriteLine("  Could not read that as a number. Example: 1500 or 1500.50");
        }
    }

    // Returns null if the input is valid, otherwise a message about the broken rule
    static string ValidateInput(decimal budget, decimal essentialExpense, decimal totalExpense)
    {
        if (budget <= 0) return "Budget must be greater than 0.";
        if (essentialExpense < 0) return "Essential expenses cannot be negative.";
        if (totalExpense < 0) return "Total expenses cannot be negative.";
        if (essentialExpense > totalExpense) return "Essential expenses cannot be greater than total expenses.";
        if (totalExpense > budget) return "Total expenses cannot be greater than the budget.";
        return null;
    }

    static ScoreResult CalculateScore(decimal budget, decimal essentialExpense, decimal totalExpense)
    {
        ScoreResult r = new ScoreResult();

        if (totalExpense == 0)
        {
            // Handled separately to avoid division by zero: full score
            r.EssentialPoints = 50m;
            r.RemainingPoints = 50m;
        }
        else
        {
            decimal remainingMoney = budget - totalExpense;
            r.EssentialPoints = (essentialExpense / totalExpense) * 50m;
            r.RemainingPoints = (remainingMoney / budget) * 50m;
        }

        r.Score = r.EssentialPoints + r.RemainingPoints;
        return r;
    }

    static string Evaluate(decimal score)
    {
        for (int i = 0; i < Thresholds.Length; i++)
        {
            if (score < Thresholds[i]) return Levels[i];
        }
        return Levels[Levels.Length - 1];
    }

    static void PrintResult(decimal budget, decimal essentialExpense, decimal totalExpense,
                            ScoreResult r, string evaluation)
    {
        Console.WriteLine();
        Console.WriteLine("--- Result ---");
        Console.WriteLine("Essential expense points : " + r.EssentialPoints.ToString("F2") + " / 50");
        Console.WriteLine("Remaining budget points  : " + r.RemainingPoints.ToString("F2") + " / 50");
        Console.WriteLine("Total score              : " + r.Score.ToString("F2") + " / 100");
        Console.WriteLine("Evaluation               : " + evaluation);

        // Comments on where points were lost
        if (totalExpense == 0)
        {
            Console.WriteLine("Comment: No spending this month, so the full score was given.");
            return;
        }

        decimal spentPercent = (totalExpense / budget) * 100m;
        decimal essentialPercent = (essentialExpense / totalExpense) * 100m;

        if (r.EssentialPoints < 25m)
            Console.WriteLine("Comment: Only " + essentialPercent.ToString("F0") +
                              "% of your spending goes to essential expenses; optional spending dominates.");
        else
            Console.WriteLine("Comment: " + essentialPercent.ToString("F0") +
                              "% of your spending consists of essential expenses.");

        if (r.RemainingPoints < 25m)
            Console.WriteLine("Comment: You spent " + spentPercent.ToString("F0") +
                              "% of your budget; the small remainder lowers the score.");
        else
            Console.WriteLine("Comment: You spent " + spentPercent.ToString("F0") +
                              "% of your budget, leaving a reasonable amount unspent.");
    }

    // Keeps essential expenses fixed and reduces optional spending to find
    // how much must be cut to reach the next level.
    static void NextLevelAdvice(decimal budget, decimal essentialExpense, decimal totalExpense, decimal score)
    {
        int nextIndex = -1;
        for (int i = 0; i < Thresholds.Length; i++)
        {
            if (score < Thresholds[i]) { nextIndex = i; break; }
        }

        if (nextIndex == -1)
        {
            Console.WriteLine("\nCongratulations, you are at the highest level.");
            return;
        }

        decimal targetScore = Thresholds[nextIndex];
        string targetLevel = Levels[nextIndex + 1];

        // Total spending can be lowered at most down to the essential expenses.
        // The score rises as spending falls, so reducing step by step is enough.
        decimal testedTotal = totalExpense;
        decimal reduced = 0m;
        decimal step = 1m;
        bool reached = false;

        while (testedTotal > essentialExpense)
        {
            decimal cut = Math.Min(step, testedTotal - essentialExpense);
            testedTotal -= cut;
            reduced += cut;

            if (CalculateScore(budget, essentialExpense, testedTotal).Score >= targetScore)
            {
                reached = true;
                break;
            }
        }

        Console.WriteLine();
        if (reached)
        {
            Console.WriteLine("To reach the next level (" + targetLevel + ", at least " + targetScore.ToString("F0") +
                              " points), reduce your optional spending by about " +
                              Math.Ceiling(reduced).ToString("N0") + " TRY.");
        }
        else
        {
            Console.WriteLine("Even if all optional spending were removed, the " + targetLevel +
                              " level cannot be reached with these essential expenses; " +
                              "the budget looks too small for them.");
        }
    }
}
