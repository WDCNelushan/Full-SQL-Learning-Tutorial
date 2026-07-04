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

-- Triggers in SQL

USE parks_and_recreation;
DELIMITER $$

CREATE TRIGGER employee_insert2
	AFTER INSERT ON employee_salary
    FOR EACH ROW
    
BEGIN
    INSERT INTO employee_demographics (employee_id, first_name, last_name) VALUES (NEW.employee_id,NEW.first_name,NEW.last_name);
END $$

DELIMITER ; 

INSERT INTO employee_salary (employee_id, first_name, last_name, occupation, salary, dept_id)
VALUES(13, 'Jean-Ralphio', 'Saperstein', 'Entertainment 720 CEO', 1000000, NULL);

select * 
from parks_and_recreation.employee_demographics;

select * 
from parks_and_recreation.employee_salary;

select * 
from parks_and_recreation.parks_departments;

-- Example 1: AFTER INSERT Trigger (Logging)

-- create an audit log table
CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action VARCHAR(50),
    table_name VARCHAR(50),
    employee_id INT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- create a trigger that logs every new employee added
DELIMITER $$

CREATE TRIGGER after_employee_insert
AFTER INSERT ON employee_demographics
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (action, table_name, employee_id)
    VALUES ('INSERT', 'employee_demographics', NEW.employee_id);
END $$

DELIMITER ;

-- Test it
INSERT INTO employee_demographics (employee_id, first_name, last_name, age, gender, birth_date)
VALUES (14, 'Violet', 'Grunemann', 5, 'Female', '2021-01-01');

SELECT * FROM audit_log;
-- You'll see a new log entry automatically created!

-- Example 2: BEFORE INSERT Trigger (Validation/Auto-fill)

-- Let's automatically set a default age if none is provided:
DELIMITER $$

CREATE TRIGGER before_employee_insert
BEFORE INSERT ON employee_demographics
FOR EACH ROW
BEGIN
    IF NEW.age IS NULL THEN
        SET NEW.age = 0;
    END IF;
    
    IF NEW.first_name IS NULL OR NEW.first_name = '' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'First name cannot be empty!';
    END IF;
END $$

DELIMITER ;

-- This works (age auto-filled to 0)
INSERT INTO employee_demographics (employee_id, first_name, last_name, gender, birth_date)
VALUES (15, 'Test', 'User', 'Male', '1990-01-01');

-- This fails with error (first name empty)
INSERT INTO employee_demographics (employee_id, first_name, last_name, age, gender, birth_date)
VALUES (16, '', 'User', 25, 'Male', '1990-01-01');

-- Example 3: AFTER UPDATE Trigger (Tracking Changes)

-- Create a salary history table:
CREATE TABLE salary_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    old_salary INT,
    new_salary INT,
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Now create a trigger to log salary changes:
DELIMITER $$

CREATE TRIGGER after_salary_update
AFTER UPDATE ON employee_salary
FOR EACH ROW
BEGIN
    IF OLD.salary != NEW.salary THEN
        INSERT INTO salary_history (employee_id, old_salary, new_salary)
        VALUES (OLD.employee_id, OLD.salary, NEW.salary);
    END IF;
END $$

DELIMITER ;

-- Give Leslie a raise
UPDATE employee_salary SET salary = 85000 WHERE employee_id = 1;

-- Check the history
SELECT * FROM salary_history;
-- You'll see Leslie's salary change from 75000 to 85000


-- Example 4: BEFORE DELETE Trigger (Prevent Deletion)
-- Let's prevent anyone from deleting employees in department 1:

DELIMITER $$

CREATE TRIGGER before_employee_delete
BEFORE DELETE ON employee_salary
FOR EACH ROW
BEGIN
    IF OLD.dept_id = 1 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot delete employees from Department 1!';
    END IF;
END $$

DELIMITER ;

-- This fails (Leslie is in dept 1)
DELETE FROM employee_salary WHERE employee_id = 1;

-- This works (Ann is in dept 4)
DELETE FROM employee_salary WHERE employee_id = 7;

-- Example 5: AFTER DELETE Trigger (Cleanup)
-- When an employee is deleted from demographics, also clean up their salary record:

DELIMITER $$

CREATE TRIGGER after_employee_delete
AFTER DELETE ON employee_demographics
FOR EACH ROW
BEGIN
    DELETE FROM employee_salary WHERE employee_id = OLD.employee_id;
    
    INSERT INTO audit_log (action, table_name, employee_id)
    VALUES ('DELETE', 'employee_demographics', OLD.employee_id);
END $$

DELIMITER ;


-- Events in SQL

show variables Like "event%";

-- Example 1: One-Time Event
-- Create an event that runs once at a specific time:

DELIMITER $$

CREATE EVENT birthday_reminder
ON SCHEDULE AT '2026-07-05 09:00:00'
DO
BEGIN
    INSERT INTO audit_log (action, table_name)
    VALUES ('REMINDER', 'Check birthdays today!');
END $$

DELIMITER ;

-- Example 2: Recurring Event (Every Hour)
-- Create an event that logs database stats every hour:
DELIMITER $$

CREATE EVENT daily_cleanup
ON SCHEDULE EVERY 1 DAY
STARTS (TIMESTAMP(CURRENT_DATE) + INTERVAL 1 DAY)
DO
BEGIN
    DELETE FROM audit_log 
    WHERE changed_at < DATE_SUB(NOW(), INTERVAL 30 DAY);
    
    INSERT INTO audit_log (action, table_name)
    VALUES ('CLEANUP', 'Removed logs older than 30 days');
END $$

DELIMITER ;

-- Example 4: Weekly Salary Report Event
-- Create an event that generates a weekly salary summary:

DELIMITER $$

CREATE EVENT weekly_salary_report
ON SCHEDULE EVERY 1 WEEK
STARTS '2026-07-06 08:00:00'
DO
BEGIN
    CREATE TEMPORARY TABLE IF NOT EXISTS weekly_reports (
        report_date DATE,
        total_employees INT,
        avg_salary DECIMAL(10,2),
        total_payroll INT
    );
    
    INSERT INTO weekly_reports
    SELECT 
        CURDATE(),
        COUNT(*),
        AVG(salary),
        SUM(salary)
    FROM employee_salary;
END $$

DELIMITER ;

-- Example 5: Event with Complex Schedule
-- Run every 15 minutes during business hours (9 AM to 5 PM):

DELIMITER $$

CREATE EVENT business_hours_monitor
ON SCHEDULE EVERY 15 MINUTE
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    IF HOUR(NOW()) BETWEEN 9 AND 17 THEN
        -- Only run during business hours
        INSERT INTO audit_log (action, table_name)
        VALUES ('MONITOR', CONCAT('Active at ', NOW()));
    END IF;
END $$

DELIMITER ;

-- we can drop or alter these events like this:
DROP EVENT IF EXISTS delete_retirees;
DELIMITER $$
CREATE EVENT delete_retirees
ON SCHEDULE EVERY 30 SECOND
DO BEGIN
	DELETE
	FROM parks_and_recreation.employee_demographics
    WHERE age >= 60;
END $$


-- if we run it again you can see Jerry is now fired -- or I mean retired
SELECT * 
FROM parks_and_recreation.employee_demographics;