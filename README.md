# 🏞️ Parks and Recreation SQL Bootcamp Project

Welcome to my comprehensive SQL Bootcamp project! This repository contains the complete database schema, dummy data, and advanced SQL queries based on the **Parks and Recreation** TV show. 

This project serves as both a portfolio piece and a complete cheat sheet for my SQL learning journey, covering everything from basic `SELECT` statements to advanced Window Functions and Database Automation.

---

## 📊 Database Schema
The database consists of three main relational tables:
1. **`employee_demographics`**: Stores personal info (age, gender, birth date).
2. **`employee_salary`**: Stores professional info (occupation, salary, department ID). *Note: Ron Swanson (ID 2) is intentionally missing from demographics to test `LEFT/RIGHT JOIN` behaviors!*
3. **`parks_departments`**: Stores the names of the various Pawnee city departments.

---

## 🧠 Core SQL Concepts Covered

### 1. Basic Retrieval & Filtering
* **`SELECT` & `DISTINCT`**: Fetching specific columns and removing duplicates.
* **`WHERE` Clause**: Filtering rows using Comparison (`=`, `>`, `<`), Logical (`AND`, `OR`, `NOT`), and Special operators.
* **Special Operators**: 
  * `LIKE` (Pattern matching with `%` and `_`)
  * `BETWEEN` (Inclusive ranges)
  * `IS NULL` / `IS NOT NULL` (Handling missing data)
* **`LIMIT`**: Restricting the number of rows returned.

### 2. Aggregation & Grouping
* **Aggregate Functions**: `COUNT()`, `SUM()`, `AVG()`, `MAX()`, `MIN()`.
* **`GROUP BY`**: Squishing rows together to create summaries.
* **`HAVING`**: Filtering summarized groups (used after `GROUP BY`, unlike `WHERE`).
* **`ORDER BY`**: Sorting the final result set (`ASC` / `DESC`).

### 3. Table Relationships (Joins & Unions)
* **`INNER JOIN`**: Returns only matching rows from both tables.
* **`LEFT / RIGHT JOIN`**: Keeps all rows from one side, filling missing matches with `NULL`.
* **`SELF JOIN`**: Joining a table to itself (useful for hierarchies or comparing rows).
* **Set Operations**: 
  * `UNION` / `UNION ALL` (Stacking results vertically).
  * Emulating `INTERSECT` and `EXCEPT` using `JOIN` and `IN`.

### 4. Data Manipulation & Formatting
* **String Functions**: `UPPER()`, `LOWER()`, `LENGTH()`, `TRIM()`, `SUBSTRING()`, `REPLACE()`, `CONCAT()`, `LOCATE()`.
* **`CASE` Statements**: Adding IF/THEN/ELSE logic directly inside queries to create custom categories and flags.
* **Aliasing (`AS`)**: Renaming columns and tables for readability.

---

## ⚙️ Advanced SQL & Automation

### 1. Subqueries & CTEs
* **Subqueries**: Nesting queries inside `WHERE`, `FROM`, or `SELECT` clauses (including Correlated Subqueries and `EXISTS`).
* **CTEs (Common Table Expressions)**: Using `WITH` to create clean, readable, temporary result sets that can be referenced multiple times in a single query.

### 2. Window Functions
Performing calculations across a "window" of rows without collapsing them like `GROUP BY`.
* **Ranking**: `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `NTILE()`.
* **Value Extraction**: `LAG()` (previous row) and `LEAD()` (next row).
* **Running Totals**: Using `SUM() OVER()` or `AVG() OVER()`.

### 3. Temporary Tables
Using `CREATE TEMPORARY TABLE` to store intermediate results for complex, multi-step ETL processes or heavy analytical calculations that need to be indexed or reused across multiple queries in a session.

### 4. Database Objects & Automation
* **Stored Procedures**: Pre-compiled, reusable SQL scripts with `IN`, `OUT`, and `INOUT` parameters, control flow (`IF/ELSE`, `WHILE`), and error handling.
* **Triggers**: Automated actions that fire `BEFORE` or `AFTER` `INSERT`, `UPDATE`, or `DELETE` events (used for audit logging and data validation).
* **Events**: Scheduled tasks (like cron jobs) that run automatically at specific intervals (e.g., daily cleanups, hourly stats).
