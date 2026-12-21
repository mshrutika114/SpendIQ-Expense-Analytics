
-- SpendIQ: Supplier and Invoice Risk Analysis
-- Database: spendiq
-- Snapshot date: 2026-12-21

USE spendiq;


-- 1. Invoice payment status summary
SELECT
    Payment_Status,
    COUNT(*) AS invoice_count,
    ROUND(SUM(Invoice_Amount), 2) AS total_invoice_value
FROM invoices
GROUP BY Payment_Status
ORDER BY total_invoice_value DESC;


-- 2. Invoice aging and payment risk
SELECT
    CASE
        WHEN Payment_Status = 'Paid' THEN 'Paid'
        WHEN STR_TO_DATE(Due_Date, '%Y-%m-%d') < '2026-12-21'
            THEN 'Past Due'
        WHEN STR_TO_DATE(Due_Date, '%Y-%m-%d') = '2026-12-21'
            THEN 'Due Today'
        ELSE 'Not Yet Due'
    END AS aging_status,
    COUNT(*) AS invoice_count,
    ROUND(SUM(Invoice_Amount), 2) AS invoice_value
FROM invoices
GROUP BY aging_status
ORDER BY invoice_count DESC;


-- 3. Overdue status mismatches
-- Invoices marked Overdue but with future due dates
SELECT
    Invoice_ID,
    Invoice_Number,
    Supplier_ID,
    Due_Date,
    Invoice_Amount,
    Payment_Status
FROM invoices
WHERE Payment_Status = 'Overdue'
  AND STR_TO_DATE(Due_Date, '%Y-%m-%d') > '2026-12-21';


-- 4. Past-due invoices by supplier
SELECT
    Supplier_ID,
    COUNT(*) AS past_due_invoice_count,
    ROUND(SUM(Invoice_Amount), 2) AS past_due_invoice_value
FROM invoices
WHERE Payment_Status <> 'Paid'
  AND STR_TO_DATE(Due_Date, '%Y-%m-%d') < '2026-12-21'
GROUP BY Supplier_ID
ORDER BY past_due_invoice_value DESC
LIMIT 10;


-- 5. Supplier transaction exposure
SELECT
    s.Supplier_ID,
    s.Supplier_Name,
    s.Supplier_Category,
    s.Approval_Status,
    s.Supplier_Status,
    COUNT(t.Transaction_ID) AS transaction_count,
    ROUND(COALESCE(SUM(t.Amount), 0), 2) AS transaction_value
FROM suppliers s
LEFT JOIN transactions t
    ON s.Supplier_ID = t.Supplier_ID
GROUP BY
    s.Supplier_ID,
    s.Supplier_Name,
    s.Supplier_Category,
    s.Approval_Status,
    s.Supplier_Status
ORDER BY transaction_value DESC;


-- 6. Supplier approval and status review
SELECT
    s.Supplier_ID,
    s.Supplier_Name,
    s.Approval_Status,
    s.Supplier_Status,
    COUNT(t.Transaction_ID) AS transaction_count,
    ROUND(COALESCE(SUM(t.Amount), 0), 2) AS transaction_value
FROM suppliers s
LEFT JOIN transactions t
    ON s.Supplier_ID = t.Supplier_ID
WHERE s.Approval_Status <> 'Approved'
   OR s.Supplier_Status <> 'Active'
GROUP BY
    s.Supplier_ID,
    s.Supplier_Name,
    s.Approval_Status,
    s.Supplier_Status
ORDER BY transaction_value DESC;


-- 7. Invoice totals by supplier
SELECT
    s.Supplier_ID,
    s.Supplier_Name,
    COUNT(i.Invoice_ID) AS invoice_count,
    ROUND(COALESCE(SUM(i.Invoice_Amount), 0), 2) AS invoice_value
FROM suppliers s
LEFT JOIN invoices i
    ON s.Supplier_ID = i.Supplier_ID
GROUP BY s.Supplier_ID, s.Supplier_Name
ORDER BY invoice_value DESC;


-- 8. Duplicate invoice number check
SELECT
    Supplier_ID,
    Invoice_Number,
    COUNT(*) AS duplicate_count
FROM invoices
GROUP BY Supplier_ID, Invoice_Number
HAVING COUNT(*) > 1;


-- 9. Invoice payment status versus due date
SELECT
    Payment_Status,
    CASE
        WHEN STR_TO_DATE(Due_Date, '%Y-%m-%d') < '2026-12-21'
            THEN 'Past Due'
        WHEN STR_TO_DATE(Due_Date, '%Y-%m-%d') = '2026-12-21'
            THEN 'Due Today'
        ELSE 'Not Yet Due'
    END AS due_date_category,
    COUNT(*) AS invoice_count,
    ROUND(SUM(Invoice_Amount), 2) AS invoice_value
FROM invoices
GROUP BY Payment_Status, due_date_category
ORDER BY Payment_Status, due_date_category;

