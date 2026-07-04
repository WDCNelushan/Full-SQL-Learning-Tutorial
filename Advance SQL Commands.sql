-- Using Common Table Expressions (CTE)
-- A CTE allows you to define a subquery block that can be referenced within the main query. 
-- It is particularly useful for recursive queries or queries that require referencing a higher level

-- First, CTEs start using a "With" Keyword. Now we get to name this CTE anything we want
-- Then we say as and within the parenthesis we build our subquery/table we want
WITH CTE_Example AS 
(
SELECT gender, SUM(salary), MIN(salary), MAX(salary), COUNT(salary), AVG(salary)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
GROUP BY gender
)
-- directly after using it we can query the CTE
SELECT *
FROM CTE_Example;


-- Now if I come down here, it won't work because it's not using the same syntax
SELECT *
FROM CTE_Example;



-- Now we can use the columns within this CTE to do calculations on this data that
-- we couldn't have done without it.

WITH CTE_Example AS 
(
SELECT gender, SUM(salary), MIN(salary), MAX(salary), COUNT(salary)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
GROUP BY gender
)
-- notice here I have to use back ticks to specify the table names  - without them it doesn't work
SELECT gender, ROUND(AVG(`SUM(salary)`/`COUNT(salary)`),2)
FROM CTE_Example
GROUP BY gender;



-- we also have the ability to create multiple CTEs with just one With Expression

WITH CTE_Example AS 
(
SELECT employee_id, gender, birth_date
FROM employee_demographics dem
WHERE birth_date > '1985-01-01'
), -- just have to separate by using a comma
CTE_Example2 AS 
(
SELECT employee_id, salary
FROM parks_and_recreation.employee_salary
WHERE salary >= 50000
)
-- Now if we change this a bit, we can join these two CTEs together
SELECT *
FROM CTE_Example cte1
LEFT JOIN CTE_Example2 cte2
	ON cte1. employee_id = cte2. employee_id;


-- the last thing I wanted to show you is that we can actually make our life easier by renaming the columns in the CTE
-- let's take our very first CTE we made. We had to use tick marks because of the column names

-- we can rename them like this
WITH CTE_Example (gender, sum_salary, min_salary, max_salary, count_salary) AS 
(
SELECT gender, SUM(salary), MIN(salary), MAX(salary), COUNT(salary)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
GROUP BY gender
)
-- notice here I have to use back ticks to specify the table names  - without them it doesn't work
SELECT gender, ROUND(AVG(sum_salary/count_salary),2)
FROM CTE_Example
GROUP BY gender;

-- Finding Above-Average Earners
WITH AvgSalary AS (
    SELECT AVG(salary) AS avg_salary
    FROM employee_salary
)
SELECT first_name, last_name, salary, 
       salary - (SELECT avg_salary FROM AvgSalary) AS above_average
FROM employee_salary
WHERE salary > (SELECT avg_salary FROM AvgSalary);

-- Find the top earner in each department:
WITH RankedEmployees AS (
    SELECT first_name, last_name, dept_id, salary,
           ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rank_num
    FROM employee_salary
)
SELECT first_name, last_name, dept_id, salary
FROM RankedEmployees
WHERE rank_num = 1;

--  CTE for Running Totals
WITH SalaryRunning AS (
    SELECT first_name, salary,
           SUM(salary) OVER (ORDER BY employee_id) AS running_total
    FROM employee_salary
)
SELECT first_name, salary, running_total,
       running_total - salary AS previous_total
FROM SalaryRunning;

-- Comparing Employees to Department Average
WITH DeptAverages AS (
    SELECT dept_id, AVG(salary) AS dept_avg
    FROM employee_salary
    GROUP BY dept_id
)
SELECT e.first_name, e.dept_id, e.salary, d.dept_avg,
       e.salary - d.dept_avg AS diff_from_dept_avg
FROM employee_salary e
JOIN DeptAverages d ON e.dept_id = d.dept_id
ORDER BY e.dept_id, e.salary DESC;

-- Finding Employees with Salary Above Both Company and Department Average
WITH CompanyAvg AS (
    SELECT AVG(salary) AS company_avg
    FROM employee_salary
),
DeptAvg AS (
    SELECT dept_id, AVG(salary) AS dept_avg
    FROM employee_salary
    GROUP BY dept_id
)
SELECT e.first_name, e.last_name, e.dept_id, e.salary,
       c.company_avg, d.dept_avg
FROM employee_salary e
CROSS JOIN CompanyAvg c
JOIN DeptAvg d ON e.dept_id = d.dept_id
WHERE e.salary > c.company_avg 
  AND e.salary > d.dept_avg;
  
-- Column list
WITH EmployeeInfo (name, dept, pay) AS (
    SELECT CONCAT(first_name, ' ', last_name), dept_id, salary
    FROM employee_salary
)
SELECT * FROM EmployeeInfo WHERE pay > 60000;

-- CTEs work with INSERT, UPDATE, DELETE too:
WITH HighEarners AS (
    SELECT employee_id FROM employee_salary WHERE salary > 70000
)
UPDATE employee_salary
SET salary = salary * 1.1
WHERE employee_id IN (SELECT employee_id FROM HighEarners);

-- Temporary Tables in SQL

-- Creating a Temporary Table from Scratch

CREATE TEMPORARY TABLE temp_dept_stats (
    dept_id INT,
    dept_name VARCHAR(50),
    avg_salary DECIMAL(10,2),
    employee_count INT
);

INSERT INTO temp_dept_stats
SELECT 
    e.dept_id,
    d.department_name,
    AVG(e.salary),
    COUNT(*)
FROM employee_salary e
JOIN parks_departments d ON e.dept_id = d.department_id
GROUP BY e.dept_id, d.department_name;

SELECT * FROM temp_dept_stats WHERE avg_salary > 50000;

-- Creating a Temp Table from a Query (Faster!)

CREATE TEMPORARY TABLE temp_high_earners1 AS
SELECT first_name, last_name, salary, dept_id
FROM employee_salary
WHERE salary > 60000;

-- Query 1: Count high earners by department
SELECT dept_id, COUNT(*) AS high_earner_count
FROM temp_high_earners1
GROUP BY dept_id;

-- Query 2: Find high earners in Parks and Recreation
SELECT first_name, last_name, salary
FROM temp_high_earners
WHERE dept_id = 1;

-- Multi-Step Analysis with Temporary Tables

-- Create a temp table with employee rankings
CREATE TEMPORARY TABLE temp_employee_ranks AS
SELECT 
    first_name,
    last_name,
    salary,
    dept_id,
    ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dept_rank,
    RANK() OVER (ORDER BY salary DESC) AS overall_rank
FROM employee_salary;

-- Create another temp table for department averages
CREATE TEMPORARY TABLE temp_dept_averages AS
SELECT 
    dept_id,
    AVG(salary) AS dept_avg,
    MAX(salary) AS dept_max
FROM employee_salary
GROUP BY dept_id;

-- Join them for final analysis
SELECT 
    r.first_name,
    r.last_name,
    r.salary,
    r.dept_rank,
    d.dept_avg,
    r.salary - d.dept_avg AS diff_from_dept_avg
FROM temp_employee_ranks r
JOIN temp_dept_averages d ON r.dept_id = d.dept_id
WHERE r.dept_rank <= 3
ORDER BY r.dept_id, r.dept_rank;