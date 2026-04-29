-- 03_correct_index.sql
-- Replace the incorrect index with the corrected composite index order.
-- The query filters by department first, then applies a salary range.
-- Run after db/schema.sql and db/sample_data.sql.

DROP INDEX IF EXISTS idx_employees_wrong_order;
DROP INDEX IF EXISTS idx_employees_correct_order;
DROP INDEX IF EXISTS idx_salary_department;

CREATE INDEX idx_employees_correct_order
ON employees(department, salary);

ANALYZE employees;

EXPLAIN ANALYZE
SELECT *
FROM employees
WHERE department = 'Sales'
  AND salary > 50000;
