
-- SpendIQ Database Setup
-- Database: spendiq

CREATE DATABASE IF NOT EXISTS spendiq;

USE spendiq;

-- Verify database tables
SHOW TABLES;

-- Validate record counts across all 8 datasets
SELECT 'departments' AS table_name, COUNT(*) AS total_records FROM departments
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'policies', COUNT(*) FROM policies
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'policy_check', COUNT(*) FROM policy_check
UNION ALL
SELECT 'invoices', COUNT(*) FROM invoices
UNION ALL
SELECT 'investigations', COUNT(*) FROM investigations;

