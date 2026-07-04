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

-- Stored Procedures in SQL

CREATE PROCEDURE large_salaries()
SELECT *
FROM employee_salary
WHERE salary >= 60000;

CALL large_salaries();

-- Now how we have written is not actually best practice.alter
-- Usually when writing a stored procedure you don't have a simple query like that. It's usually more complex

-- if we tried to add another query to this stored procedure it wouldn't work. It's a separate query:
CREATE PROCEDURE large_salaries2()
SELECT *
FROM employee_salary
WHERE salary >= 60000;
SELECT *
FROM employee_salary
WHERE salary >= 50000;

DELIMITER $$
CREATE PROCEDURE large_salaries2()
BEGIN
	SELECT *
	FROM employee_salary
	WHERE salary >= 60000;
	SELECT *
	FROM employee_salary
	WHERE salary >= 50000;
END $$

-- now we change the delimiter back after we use it to make it default again
DELIMITER ;

-- let's refresh to see the SP
-- now we can run this stored procedure
CALL large_salaries2();

-- it's going to drop the procedure if it already exists.
USE `parks_and_recreation`;
DROP procedure IF EXISTS `large_salaries3`;
-- it automatically adds the dilimiter for us
DELIMITER $$
CREATE PROCEDURE large_salaries3()
BEGIN
	SELECT *
	FROM employee_salary
	WHERE salary >= 60000;
	SELECT *
	FROM employee_salary
	WHERE salary >= 50000;
END $$

DELIMITER ;

CALL large_order_totals3();

-- we can also add parameters
USE `parks_and_recreation`;
DROP procedure IF EXISTS `large_salaries3`;
-- it automatically adds the dilimiter for us
DELIMITER $$
CREATE PROCEDURE large_salaries3(employee_id_param INT)
BEGIN
	SELECT *
	FROM employee_salary
	WHERE salary >= 60000
    AND employee_id_param = employee_id;
END $$

DELIMITER ;

CALL large_salaries3(1);

-- shows all employees with their department names
DELIMITER $$
CREATE PROCEDURE GetAllEmployees()
BEGIN
    SELECT 
        e.first_name,
        e.last_name,
        e.salary,
        d.department_name
    FROM employee_salary e
    JOIN parks_departments d ON e.dept_id = d.department_id
    ORDER BY d.department_name, e.last_name;
END $$
DELIMITER ;

CALL GetAllEmployees();

-- Stored Procedure with IN Parameters (Input)

DELIMITER $$
CREATE PROCEDURE GetEmployeesByDepartment(IN dept_id_input INT)
BEGIN
    SELECT 
        first_name,
        last_name,
        salary,
        occupation
    FROM employee_salary
    WHERE dept_id = dept_id_input;
END $$
DELIMITER ;

CALL GetEmployeesByDepartment(1);  -- Returns all employees in department 1
CALL GetEmployeesByDepartment(3);  -- Returns all employees in department 3

-- Multiple IN Parameters

DELIMITER $$
CREATE PROCEDURE GetEmployeesBySalaryRange(IN min_salary INT, IN max_salary INT)
BEGIN
    SELECT 
        first_name,
        last_name,
        salary
    FROM employee_salary
    WHERE salary BETWEEN min_salary AND max_salary
    ORDER BY salary DESC;
END $$
DELIMITER ;

CALL GetEmployeesBySalaryRange(50000, 70000);
CALL GetEmployeesBySalaryRange(70000, 100000);

-- OUT Parameters (Output)

DELIMITER $$
CREATE PROCEDURE GetDepartmentStats(IN dept_id_input INT, OUT emp_count INT, OUT avg_sal DECIMAL(10,2))
BEGIN
    SELECT COUNT(*), AVG(salary) INTO emp_count, avg_sal
    FROM employee_salary
    WHERE dept_id = dept_id_input;
END $$
DELIMITER ;

CALL GetDepartmentStats(1, @count, @avg_salary);
SELECT @count AS employee_count, @avg_salary AS average_salary;

-- INOUT Parameters (Input AND Output). INOUT parameters can both receive a value and return a modified value.

DELIMITER $$
CREATE PROCEDURE DoubleSalary(INOUT salary_value INT)
BEGIN
    SET salary_value = salary_value * 2;
END $$
DELIMITER ;

SET @my_salary = 50000;
CALL DoubleSalary(@my_salary);
SELECT @my_salary;  -- Result: 100000

-- Stored Procedure with Control Flow (IF/ELSE)

DELIMITER $$
CREATE PROCEDURE GetSalaryCategory(IN emp_id INT)
BEGIN
    DECLARE emp_salary INT;
    DECLARE category VARCHAR(20);
    
    -- Get the salary
    SELECT salary INTO emp_salary
    FROM employee_salary
    WHERE employee_id = emp_id;
    
    -- Determine category
    IF emp_salary > 70000 THEN
        SET category = 'High Earner';
    ELSEIF emp_salary > 50000 THEN
        SET category = 'Mid Earner';
    ELSE
        SET category = 'Entry Level';
    END IF;
    
    -- Return result
    SELECT 
        emp_id AS employee_id,
        emp_salary AS salary,
        category AS salary_category;
END $$
DELIMITER ;

CALL GetSalaryCategory(1);  -- Leslie Knope
CALL GetSalaryCategory(3);  -- Tom Haverford

