
-- =====================================================
-- SpendIQ: Investigation Management & Risk Analysis
-- Database: spendiq
-- Snapshot Date: 2026-12-21
-- =====================================================

USE spendiq;

-- 1. Total investigation records
SELECT
    COUNT(*) AS total_investigations
FROM investigations;

-- 2. Investigation status distribution
SELECT
    Investigation_Status,
    COUNT(*) AS total_cases
FROM investigations
GROUP BY Investigation_Status
ORDER BY total_cases DESC;

-- 3. Investigation severity distribution
SELECT
    Severity,
    COUNT(*) AS total_cases
FROM investigations
GROUP BY Severity
ORDER BY
    CASE Severity
        WHEN 'Critical' THEN 1
        WHEN 'High' THEN 2
        WHEN 'Medium' THEN 3
        WHEN 'Low' THEN 4
        ELSE 5
    END;

-- 4. Unresolved cases by severity
SELECT
    Severity,
    COUNT(*) AS unresolved_cases
FROM investigations
WHERE Investigation_Status IN ('Open', 'In Progress')
GROUP BY Severity
ORDER BY unresolved_cases DESC;

-- 5. Investigation workload by assigned team
SELECT
    Assigned_Team,
    COUNT(*) AS total_cases,
    SUM(CASE
        WHEN Investigation_Status = 'Open' THEN 1
        ELSE 0
    END) AS open_cases,
    SUM(CASE
        WHEN Investigation_Status = 'In Progress' THEN 1
        ELSE 0
    END) AS in_progress_cases,
    SUM(CASE
        WHEN Investigation_Status = 'Closed' THEN 1
        ELSE 0
    END) AS closed_cases
FROM investigations
GROUP BY Assigned_Team
ORDER BY total_cases DESC;

-- 6. Closure rate by assigned team
SELECT
    Assigned_Team,
    COUNT(*) AS total_cases,
    SUM(CASE
        WHEN Investigation_Status = 'Closed' THEN 1
        ELSE 0
    END) AS closed_cases,
    ROUND(
        100.0 * SUM(CASE
            WHEN Investigation_Status = 'Closed' THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS closure_rate_percentage
FROM investigations
GROUP BY Assigned_Team
ORDER BY closure_rate_percentage DESC;

-- 7. Investigation resolution time
SELECT
    Assigned_Team,
    COUNT(*) AS closed_cases,
    ROUND(AVG(
        DATEDIFF(
            STR_TO_DATE(Closure_Date, '%Y-%m-%d'),
            STR_TO_DATE(Investigation_Date, '%Y-%m-%d')
        )
    ), 2) AS avg_resolution_days
FROM investigations
WHERE Investigation_Status = 'Closed'
  AND Closure_Date IS NOT NULL
  AND Investigation_Date IS NOT NULL
GROUP BY Assigned_Team
ORDER BY avg_resolution_days;

-- 8. Age of unresolved investigations
SELECT
    Investigation_ID,
    Assigned_Team,
    Severity,
    Investigation_Type,
    Investigation_Status,
    DATEDIFF(
        '2026-12-21',
        STR_TO_DATE(Investigation_Date, '%Y-%m-%d')
    ) AS days_since_investigation
FROM investigations
WHERE Investigation_Status IN ('Open', 'In Progress')
  AND Investigation_Date IS NOT NULL
  AND STR_TO_DATE(Investigation_Date, '%Y-%m-%d') <= '2026-12-21'
ORDER BY days_since_investigation DESC;

-- 9. Critical and High unresolved cases
SELECT
    Investigation_ID,
    Assigned_Team,
    Investigation_Type,
    Severity,
    Investigation_Status,
    Investigation_Finding
FROM investigations
WHERE Severity IN ('Critical', 'High')
  AND Investigation_Status IN ('Open', 'In Progress')
ORDER BY
    CASE Severity
        WHEN 'Critical' THEN 1
        WHEN 'High' THEN 2
        ELSE 3
    END,
    Investigation_Date;

-- 10. Investigation findings distribution
SELECT
    Investigation_Finding,
    COUNT(*) AS total_cases
FROM investigations
GROUP BY Investigation_Finding
ORDER BY total_cases DESC;

-- 11. Investigation type analysis
SELECT
    Investigation_Type,
    COUNT(*) AS total_cases,
    SUM(CASE
        WHEN Investigation_Status IN ('Open', 'In Progress')
        THEN 1 ELSE 0
    END) AS unresolved_cases,
    SUM(CASE
        WHEN Investigation_Status = 'Closed'
        THEN 1 ELSE 0
    END) AS closed_cases
FROM investigations
GROUP BY Investigation_Type
ORDER BY total_cases DESC;

-- 12. Future-dated investigation records
SELECT
    Investigation_ID,
    Investigation_Date,
    Investigation_Status,
    Assigned_Team,
    Severity
FROM investigations
WHERE STR_TO_DATE(Investigation_Date, '%Y-%m-%d') > '2026-12-21'
ORDER BY Investigation_Date;

-- 13. Link investigation records to transactions
SELECT
    COUNT(*) AS transaction_linked_cases,
    COUNT(DISTINCT i.Transaction_ID) AS unique_transactions
FROM investigations i
INNER JOIN transactions t
    ON i.Transaction_ID = t.Transaction_ID
WHERE i.Transaction_ID IS NOT NULL;

-- 14. Link investigation records to invoices
SELECT
    COUNT(*) AS invoice_linked_cases,
    COUNT(DISTINCT i.Invoice_ID) AS unique_invoices
FROM investigations i
INNER JOIN invoices inv
    ON i.Invoice_ID = inv.Invoice_ID
WHERE i.Invoice_ID IS NOT NULL;

-- 15. Unmatched transaction references
SELECT
    i.Investigation_ID,
    i.Transaction_ID
FROM investigations i
LEFT JOIN transactions t
    ON i.Transaction_ID = t.Transaction_ID
WHERE i.Transaction_ID IS NOT NULL
  AND t.Transaction_ID IS NULL;

-- 16. Unmatched invoice references
SELECT
    i.Investigation_ID,
    i.Invoice_ID
FROM investigations i
LEFT JOIN invoices inv
    ON i.Invoice_ID = inv.Invoice_ID
WHERE i.Invoice_ID IS NOT NULL
  AND inv.Invoice_ID IS NULL;

