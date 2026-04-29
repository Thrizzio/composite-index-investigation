# Changes.md

## Slow Query

The query being tested comes from `db/queries.sql`:

```sql
SELECT *
FROM employees
WHERE department = 'Sales'
  AND salary > 50000;
```

This query filters employees by `department` first and then applies a salary range filter.

## Original Behavior

The starter schema creates this composite index:

```sql
CREATE INDEX idx_salary_department ON employees(salary, department);
```

This index starts with `salary`, but the query's main equality filter is on `department`. Because the sample table is very small, PostgreSQL may choose a Sequential Scan even when an index exists. With larger data, this index order is still weak for the tested query pattern.

## Incorrect Index Experiment

The incorrect index used for the experiment is:

```sql
CREATE INDEX idx_employees_wrong_order ON employees(salary, department);
```

This index order is weak because the first indexed column is `salary`, while the query filters by `department = 'Sales'` and then `salary > 50000`. PostgreSQL cannot use the `department` condition as the left-most part of this index.

## Corrected Index

The corrected index is:

```sql
CREATE INDEX idx_employees_correct_order ON employees(department, salary);
```

This order matches the query better because PostgreSQL can first find rows for one department and then apply the salary range inside that department.

## Left-Most Prefix Rule

PostgreSQL can use a composite index most effectively when the query filters from the left-most indexed column onward.

For an index on `(department, salary)`, a query filtering by `department` can use the first part of the index. If it also filters by `salary`, PostgreSQL can use the next part too.

For an index on `(salary, department)`, the same query is weaker because it does not begin with the query's main equality filter.

## Result

The corrected index gives PostgreSQL a better plan option for the slow reporting query:

```sql
CREATE INDEX idx_employees_correct_order ON employees(department, salary);
```

On the tiny starter dataset, `EXPLAIN ANALYZE` may still show a Sequential Scan because scanning a few rows is cheap. The important improvement is that the corrected index matches the query's filtering pattern and will scale better when the `employees` table grows.

## PR Summary

- Added repeatable SQL scripts for the original query, wrong index experiment, and corrected index experiment.
- Documented why `(salary, department)` is the wrong order for the tested query.
- Added the corrected `(department, salary)` index and explained the left-most prefix rule.
- Verified the investigation with `EXPLAIN ANALYZE` statements in each experiment script.
