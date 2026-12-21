
-- SpendIQ: Data Quality Checks
-- Database: spendiq

USE spendiq;

-- 1. Check duplicate Transaction IDs
SELECT
    Transaction_ID,
    COUNT(*) AS duplicate_count
FROM transactions
GROUP BY Transaction_ID
HAVING COUNT(*) > 1;


-- 2. Check duplicate Invoice Numbers for the same Supplier
SELECT
    Supplier_ID,
    Invoice_Number,
    COUNT(*) AS duplicate_count
FROM invoices
GROUP BY Supplier_ID, Invoice_Number
HAVING COUNT(*) > 1;


-- 3. Check missing critical transaction fields
SELECT
    SUM(Transaction_ID IS NULL) AS missing_transaction_id,
    SUM(Employee_ID IS NULL) AS missing_employee_id,
    SUM(Department_ID IS NULL) AS missing_department_id,
    SUM(Supplier_ID IS NULL) AS missing_supplier_id,
    SUM(Amount IS NULL) AS missing_amount,
    SUM(Transaction_Date IS NULL) AS missing_transaction_date
FROM transactions;


-- 4. Check invalid or zero transaction amounts
SELECT *
FROM transactions
WHERE Amount IS NULL
   OR Amount <= 0;


-- 5. Check unmatched Employee IDs
SELECT t.Transaction_ID, t.Employee_ID
FROM transactions t
LEFT JOIN employees e
    ON t.Employee_ID = e.Employee_ID
WHERE e.Employee_ID IS NULL;


-- 6. Check unmatched Department IDs
SELECT t.Transaction_ID, t.Department_ID
FROM transactions t
LEFT JOIN departments d
    ON t.Department_ID = d.Department_ID
WHERE d.Department_ID IS NULL;


-- 7. Check unmatched Supplier IDs
SELECT t.Transaction_ID, t.Supplier_ID
FROM transactions t
LEFT JOIN suppliers s
    ON t.Supplier_ID = s.Supplier_ID
WHERE s.Supplier_ID IS NULL;


-- 8. Check unmatched Policy IDs
SELECT t.Transaction_ID, t.Policy_ID
FROM transactions t
LEFT JOIN policies p
    ON t.Policy_ID = p.Policy_ID
WHERE p.Policy_ID IS NULL;


-- 9. Check invalid invoice amounts
SELECT *
FROM invoices
WHERE Invoice_Amount IS NULL
   OR Invoice_Amount <= 0;


-- 10. Check invalid policy maximum amounts
SELECT *
FROM policies
WHERE Maximum_Amount IS NULL
   OR Maximum_Amount < 0;

