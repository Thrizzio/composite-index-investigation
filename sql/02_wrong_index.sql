-- 02_wrong_index.sql
-- Recreate the deliberately incorrect composite index order and test the query.
-- This mirrors the starter index problem: salary comes before department.
-- Run after db/schema.sql and db/sample_data.sql.

DROP INDEX IF EXISTS idx_employees_correct_order;
DROP INDEX IF EXISTS idx_employees_wrong_order;
DROP INDEX IF EXISTS idx_salary_department;

CREATE INDEX idx_employees_wrong_order
ON employees(salary, department);

ANALYZE employees;

EXPLAIN ANALYZE
SELECT *
FROM employees
WHERE department = 'Sales'
  AND salary > 50000;
