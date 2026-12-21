
-- SpendIQ: Policy Compliance Analysis
-- Database: spendiq
-- Purpose: Identify potential expense policy exceptions.

USE spendiq;


-- 1. Overall policy exception summary
SELECT
    CASE
        WHEN p.Expense_Allowed = 'No'
            THEN 'Prohibited Expense'
        WHEN p.Limit_Basis = 'Per Transaction'
             AND t.Amount > p.Maximum_Amount
            THEN 'Exceeds Transaction Limit'
        ELSE 'No Exception Identified'
    END AS exception_type,
    COUNT(*) AS transaction_count,
    ROUND(SUM(t.Amount), 2) AS transaction_value,
    ROUND(SUM(
        CASE
            WHEN p.Expense_Allowed = 'No' THEN t.Amount
            WHEN p.Limit_Basis = 'Per Transaction'
                 AND t.Amount > p.Maximum_Amount
                THEN t.Amount - p.Maximum_Amount
            ELSE 0
        END
    ), 2) AS potential_excess_amount
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
GROUP BY exception_type
ORDER BY transaction_count DESC;


-- 2. Prohibited expense category analysis
SELECT
    t.Expense_Category,
    COUNT(*) AS prohibited_transactions,
    ROUND(SUM(t.Amount), 2) AS prohibited_expense_value
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
WHERE p.Expense_Allowed = 'No'
GROUP BY t.Expense_Category;


-- 3. Prohibited expenses by approval status
SELECT
    t.Approval_Status,
    COUNT(*) AS transaction_count,
    ROUND(SUM(t.Amount), 2) AS total_amount
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
WHERE p.Expense_Allowed = 'No'
GROUP BY t.Approval_Status
ORDER BY transaction_count DESC;


-- 4. Approved prohibited expenses by department
SELECT
    d.Department_Name,
    COUNT(*) AS approved_prohibited_transactions,
    ROUND(SUM(t.Amount), 2) AS approved_prohibited_value
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
JOIN departments d
    ON t.Department_ID = d.Department_ID
WHERE p.Expense_Allowed = 'No'
  AND t.Approval_Status = 'Approved'
GROUP BY d.Department_Name
ORDER BY approved_prohibited_value DESC;


-- 5. Employees with the highest prohibited expense activity
SELECT
    t.Employee_ID,
    COUNT(*) AS prohibited_transaction_count,
    ROUND(SUM(t.Amount), 2) AS prohibited_expense_value,
    ROUND(AVG(t.Amount), 2) AS average_transaction_amount
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
WHERE p.Expense_Allowed = 'No'
GROUP BY t.Employee_ID
ORDER BY prohibited_expense_value DESC
LIMIT 10;


-- 6. Potential exceptions by expense category
SELECT
    t.Expense_Category,
    COUNT(*) AS total_transactions,
    SUM(
        CASE
            WHEN p.Expense_Allowed = 'No'
              OR (
                    p.Limit_Basis = 'Per Transaction'
                    AND t.Amount > p.Maximum_Amount
                 )
            THEN 1
            ELSE 0
        END
    ) AS potential_exception_transactions,
    ROUND(SUM(t.Amount), 2) AS total_spend
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
GROUP BY t.Expense_Category
ORDER BY potential_exception_transactions DESC;


-- 7. Approved prohibited transactions without a linked investigation
SELECT
    COUNT(*) AS unlinked_approved_prohibited_transactions,
    ROUND(SUM(t.Amount), 2) AS unlinked_approved_prohibited_value
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
LEFT JOIN investigations i
    ON t.Transaction_ID = i.Transaction_ID
WHERE p.Expense_Allowed = 'No'
  AND t.Approval_Status = 'Approved'
  AND i.Transaction_ID IS NULL;


-- 8. Potential excess by department
SELECT
    d.Department_Name,
    ROUND(SUM(
        CASE
            WHEN p.Expense_Allowed = 'No' THEN t.Amount
            WHEN p.Limit_Basis = 'Per Transaction'
                 AND t.Amount > p.Maximum_Amount
                THEN t.Amount - p.Maximum_Amount
            ELSE 0
        END
    ), 2) AS potential_excess_amount
FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
JOIN departments d
    ON t.Department_ID = d.Department_ID
GROUP BY d.Department_Name
ORDER BY potential_excess_amount DESC;

