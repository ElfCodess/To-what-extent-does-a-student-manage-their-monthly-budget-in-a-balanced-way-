# To-what-extent-does-a-student-manage-their-monthly-budget-in-a-balanced-way-
Running an algorithm project assignment in C#

The purpose of this study is to calculate a budget management score that numerically evaluates how a student manages their monthly budget. This score is determined by considering the share of essential expenses within total spending, as well as the amount remaining in the budget after all expenditures. The result is expressed as a score between 0 and 100, which is then classified according to predefined ranges.

The criteria selected are the ratio of essential expenditures to total expenditures, and the ratio of the remaining funds to the initial budget. The first ratio indicates the proportion of total spending allocated to essential needs, while the second shows what portion of the student's initial budget remains unspent. Both indicators are weighted equally, with each assigned a maximum of 50 points. The scoring thresholds are classification criteria developed specifically for this assignment; they are not presented as scientifically validated financial standards.

 Valid Inputs and Assumptions
* Budget must be greater than 0.
* Mandatory expenses (`zorunluHarcama`) and total expenses (`tumHarcama`) cannot be negative. 
* The following condition must hold: 0 ≤ mandatory expenses ≤ total expenses ≤ budget. Any expenditure exceeding the budget is considered an invalid input in this model. 
* All amounts pertain to the same month and are denominated in Turkish Lira (TRY); numerical values ​​including decimals (kuruş) are accepted. 
* Mandatory expenses encompass items deemed essential, such as rent, utility bills, transportation, and basic food supplies. 
* In cases where total expenses equal 0, a division-by-zero error would occur in the initial equation; therefore, this scenario is handled separately, and a score of 100 is assigned.

START
  READ budget, essentialExpense, totalExpense
  IF budget ≤ 0 OR essentialExpense < 0 OR totalExpense < 0
     OR essentialExpense > totalExpense OR totalExpense > budget THEN
    PRINT "Invalid input"
    END
  ELSE IF totalExpense = 0 THEN
    score ← 100
  ELSE
    remainingMoney ← budget - totalExpense
    equation1 ← (essentialExpense / totalExpense) × 50
    equation2 ← (remainingMoney / budget) × 50
    score ← equation1 + equation2
  IF score < 30 THEN evaluation = "Poor"
  ELSE IF score < 45 THEN evaluation = "Below average"
  ELSE IF score < 50 THEN evaluation = "Average"
  ELSE IF score < 65 THEN evaluation = "Above average"
  ELSE IF score < 70 THEN evaluation = "Good"
  ELSE evaluation = "Very good"
  PRINT score and evaluation
END
