-- 01_run_query.sql
-- Baseline plan for the starter query.
-- Run after db/schema.sql and db/sample_data.sql.

ANALYZE employees;

EXPLAIN ANALYZE
SELECT *
FROM employees
WHERE department = 'Sales'
  AND salary > 50000;
