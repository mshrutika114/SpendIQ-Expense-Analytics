

-- =========================================================
-- SpendIQ: Power BI Dashboard Views
-- Database: spendiq
-- Snapshot Date: 2026-12-21
-- =========================================================

USE spendiq;

-- 1. Base policy exception view
CREATE OR REPLACE VIEW vw_policy_exceptions AS
SELECT
    t.Transaction_ID,
    t.Employee_ID,
    t.Department_ID,
    t.Supplier_ID,
    t.Policy_ID,
    t.Transaction_Date,
    t.Expense_Category,
    t.Amount,
    t.Approval_Status,
    t.Receipt_Available,
    p.Maximum_Amount,
    p.Limit_Basis,
    p.Expense_Allowed,

    CASE
        WHEN p.Expense_Allowed = 'No'
            THEN 'Prohibited Expense'
        WHEN p.Limit_Basis = 'Per Transaction'
             AND t.Amount > p.Maximum_Amount
            THEN 'Exceeds Transaction Limit'
        ELSE 'No Exception Identified'
    END AS exception_type,

    CASE
        WHEN p.Expense_Allowed = 'No'
            THEN t.Amount
        WHEN p.Limit_Basis = 'Per Transaction'
             AND t.Amount > p.Maximum_Amount
            THEN t.Amount - p.Maximum_Amount
        ELSE 0
    END AS potential_excess_amount

FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID;


-- 2. Executive Overview
CREATE OR REPLACE VIEW vw_executive_overview AS
SELECT
    COUNT(*) AS total_transactions,
    ROUND(SUM(t.Amount), 2) AS total_spend,

    SUM(CASE
        WHEN e.exception_type <> 'No Exception Identified'
        THEN 1 ELSE 0
    END) AS potential_exception_transactions,

    ROUND(SUM(CASE
        WHEN e.exception_type <> 'No Exception Identified'
        THEN t.Amount ELSE 0
    END), 2) AS potential_exception_transaction_value,

    ROUND(SUM(e.potential_excess_amount), 2)
        AS potential_excess_amount,

    SUM(CASE
        WHEN p.Expense_Allowed = 'No'
        THEN 1 ELSE 0
    END) AS prohibited_transactions,

    ROUND(SUM(CASE
        WHEN p.Expense_Allowed = 'No'
        THEN t.Amount ELSE 0
    END), 2) AS prohibited_expense_value,

    SUM(CASE
        WHEN p.Expense_Allowed = 'No'
         AND t.Approval_Status = 'Approved'
        THEN 1 ELSE 0
    END) AS approved_prohibited_transactions,

    ROUND(SUM(CASE
        WHEN p.Expense_Allowed = 'No'
         AND t.Approval_Status = 'Approved'
        THEN t.Amount ELSE 0
    END), 2) AS approved_prohibited_value,

    SUM(CASE
        WHEN p.Expense_Allowed = 'No'
         AND t.Approval_Status = 'Approved'
         AND NOT EXISTS (
             SELECT 1
             FROM investigations i
             WHERE i.Transaction_ID = t.Transaction_ID
         )
        THEN 1 ELSE 0
    END) AS approved_prohibited_without_investigation,

    ROUND(SUM(CASE
        WHEN p.Expense_Allowed = 'No'
         AND t.Approval_Status = 'Approved'
         AND NOT EXISTS (
             SELECT 1
             FROM investigations i
             WHERE i.Transaction_ID = t.Transaction_ID
         )
        THEN t.Amount ELSE 0
    END), 2) AS unlinked_approved_prohibited_value

FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
JOIN vw_policy_exceptions e
    ON t.Transaction_ID = e.Transaction_ID;


-- 3. Policy Compliance by Department and Category
CREATE OR REPLACE VIEW vw_policy_compliance AS
SELECT
    d.Department_ID,
    d.Department_Name,
    t.Expense_Category,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN e.exception_type <> 'No Exception Identified'
        THEN 1 ELSE 0
    END) AS potential_exception_transactions,

    ROUND(
        100.0 * SUM(CASE
            WHEN e.exception_type <> 'No Exception Identified'
            THEN 1 ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS exception_rate,

    ROUND(SUM(t.Amount), 2) AS total_spend,

    ROUND(SUM(CASE
        WHEN e.exception_type <> 'No Exception Identified'
        THEN t.Amount ELSE 0
    END), 2) AS potential_exception_transaction_value,

    ROUND(SUM(e.potential_excess_amount), 2)
        AS potential_excess_amount,

    SUM(CASE
        WHEN p.Expense_Allowed = 'No'
        THEN 1 ELSE 0
    END) AS prohibited_transactions,

    ROUND(SUM(CASE
        WHEN p.Expense_Allowed = 'No'
        THEN t.Amount ELSE 0
    END), 2) AS prohibited_expense_value,

    SUM(CASE
        WHEN p.Expense_Allowed = 'No'
         AND t.Approval_Status = 'Approved'
        THEN 1 ELSE 0
    END) AS approved_prohibited_transactions,

    ROUND(SUM(CASE
        WHEN p.Expense_Allowed = 'No'
         AND t.Approval_Status = 'Approved'
        THEN t.Amount ELSE 0
    END), 2) AS approved_prohibited_value

FROM transactions t
JOIN policies p
    ON t.Policy_ID = p.Policy_ID
JOIN departments d
    ON t.Department_ID = d.Department_ID
JOIN vw_policy_exceptions e
    ON t.Transaction_ID = e.Transaction_ID

GROUP BY
    d.Department_ID,
    d.Department_Name,
    t.Expense_Category;


-- 4. Supplier and Invoice Risk
-- Aggregate transactions and invoices separately
-- to avoid many-to-many multiplication.

CREATE OR REPLACE VIEW vw_supplier_invoice_risk AS
SELECT
    s.Supplier_ID,
    s.Supplier_Name,
    s.Supplier_Category,
    s.Approval_Status,
    s.Supplier_Status,
    s.Payment_Terms_Days,

    COALESCE(tx.total_transactions, 0) AS total_transactions,
    COALESCE(tx.total_transaction_value, 0)
        AS total_transaction_value,

    COALESCE(iv.total_invoices, 0) AS total_invoices,
    COALESCE(iv.total_invoice_value, 0) AS total_invoice_value,
    COALESCE(iv.past_due_invoices, 0) AS past_due_invoices,
    COALESCE(iv.past_due_invoice_value, 0)
        AS past_due_invoice_value,
    COALESCE(iv.overdue_status_mismatches, 0)
        AS overdue_status_mismatches,
    COALESCE(iv.overdue_mismatch_value, 0)
        AS overdue_mismatch_value,
    COALESCE(iv.unpaid_invoices, 0) AS unpaid_invoices,
    COALESCE(iv.unpaid_invoice_value, 0)
        AS unpaid_invoice_value

FROM suppliers s

LEFT JOIN (
    SELECT
        Supplier_ID,
        COUNT(*) AS total_transactions,
        ROUND(SUM(Amount), 2) AS total_transaction_value
    FROM transactions
    GROUP BY Supplier_ID
) tx
    ON s.Supplier_ID = tx.Supplier_ID

LEFT JOIN (
    SELECT
        Supplier_ID,
        COUNT(*) AS total_invoices,
        ROUND(SUM(Invoice_Amount), 2) AS total_invoice_value,

        SUM(CASE
            WHEN Payment_Status <> 'Paid'
             AND STR_TO_DATE(Due_Date, '%Y-%m-%d') < '2026-12-21'
            THEN 1 ELSE 0
        END) AS past_due_invoices,

        ROUND(SUM(CASE
            WHEN Payment_Status <> 'Paid'
             AND STR_TO_DATE(Due_Date, '%Y-%m-%d') < '2026-12-21'
            THEN Invoice_Amount ELSE 0
        END), 2) AS past_due_invoice_value,

        SUM(CASE
            WHEN Payment_Status = 'Overdue'
             AND STR_TO_DATE(Due_Date, '%Y-%m-%d') >= '2026-12-21'
            THEN 1 ELSE 0
        END) AS overdue_status_mismatches,

        ROUND(SUM(CASE
            WHEN Payment_Status = 'Overdue'
             AND STR_TO_DATE(Due_Date, '%Y-%m-%d') >= '2026-12-21'
            THEN Invoice_Amount ELSE 0
        END), 2) AS overdue_mismatch_value,

        SUM(CASE
            WHEN Payment_Status = 'Unpaid'
            THEN 1 ELSE 0
        END) AS unpaid_invoices,

        ROUND(SUM(CASE
            WHEN Payment_Status = 'Unpaid'
            THEN Invoice_Amount ELSE 0
        END), 2) AS unpaid_invoice_value

    FROM invoices
    GROUP BY Supplier_ID
) iv
    ON s.Supplier_ID = iv.Supplier_ID;


-- 5. Investigation Management by Team and Severity
CREATE OR REPLACE VIEW vw_investigation_management AS
SELECT
    Assigned_Team,
    Severity,

    COUNT(*) AS total_investigations,

    SUM(CASE
        WHEN Investigation_Status = 'Open'
        THEN 1 ELSE 0
    END) AS open_cases,

    SUM(CASE
        WHEN Investigation_Status = 'In Progress'
        THEN 1 ELSE 0
    END) AS in_progress_cases,

    SUM(CASE
        WHEN Investigation_Status = 'Closed'
        THEN 1 ELSE 0
    END) AS closed_cases,

    SUM(CASE
        WHEN Investigation_Status IN ('Open', 'In Progress')
        THEN 1 ELSE 0
    END) AS unresolved_cases,

    ROUND(
        100.0 * SUM(CASE
            WHEN Investigation_Status = 'Closed'
            THEN 1 ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS closure_rate,

    ROUND(AVG(CASE
        WHEN Investigation_Status = 'Closed'
         AND STR_TO_DATE(Closure_Date, '%Y-%m-%d') IS NOT NULL
         AND STR_TO_DATE(Investigation_Date, '%Y-%m-%d') IS NOT NULL
        THEN DATEDIFF(
            STR_TO_DATE(Closure_Date, '%Y-%m-%d'),
            STR_TO_DATE(Investigation_Date, '%Y-%m-%d')
        )
        ELSE NULL
    END), 2) AS avg_resolution_days,

    ROUND(AVG(CASE
        WHEN Investigation_Status IN ('Open', 'In Progress')
         AND STR_TO_DATE(Investigation_Date, '%Y-%m-%d') <= '2026-12-21'
        THEN DATEDIFF(
            '2026-12-21',
            STR_TO_DATE(Investigation_Date, '%Y-%m-%d')
        )
        ELSE NULL
    END), 2) AS avg_unresolved_age_days,

    MAX(CASE
        WHEN Investigation_Status IN ('Open', 'In Progress')
         AND STR_TO_DATE(Investigation_Date, '%Y-%m-%d') <= '2026-12-21'
        THEN DATEDIFF(
            '2026-12-21',
            STR_TO_DATE(Investigation_Date, '%Y-%m-%d')
        )
        ELSE NULL
    END) AS oldest_unresolved_age_days,

    SUM(CASE
        WHEN STR_TO_DATE(Investigation_Date, '%Y-%m-%d') > '2026-12-21'
        THEN 1 ELSE 0
    END) AS future_dated_cases

FROM investigations
GROUP BY
    Assigned_Team,
    Severity;


-- 6. Verify that all four dashboard views exist
SHOW FULL TABLES
WHERE Table_type = 'VIEW';

-- 7. Validate dashboard view record counts
SELECT 'vw_executive_overview' AS view_name, COUNT(*) AS row_count
FROM vw_executive_overview
UNION ALL
SELECT 'vw_policy_compliance', COUNT(*)
FROM vw_policy_compliance
UNION ALL
SELECT 'vw_supplier_invoice_risk', COUNT(*)
FROM vw_supplier_invoice_risk
UNION ALL
SELECT 'vw_investigation_management', COUNT(*)
FROM vw_investigation_management;
