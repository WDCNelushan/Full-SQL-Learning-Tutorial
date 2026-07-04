select * 
from parks_and_recreation.employee_demographics;

select * 
from parks_and_recreation.employee_salary;

select * 
from parks_and_recreation.parks_departments;

-- Joins

-- Inner Join

select dem.employee_id, age, occupation
from employee_demographics AS dem
INNER JOIN employee_salary As sal
	ON dem.employee_id = sal.employee_id;
    
SELECT demo.employee_id, demo.first_name, demo.age, sal.salary
FROM employee_demographics AS demo
INNER JOIN employee_salary AS sal
    ON demo.employee_id = sal.employee_id;
    
-- LEFT OUTER Join

select *
from employee_demographics AS dem
LEFT JOIN employee_salary AS sal 
	 ON dem.employee_id = sal.employee_id
where sal.salary > 50000;

SELECT sal.employee_id, sal.first_name, sal.salary, demo.age
FROM employee_salary AS sal
LEFT JOIN employee_demographics AS demo
    ON sal.employee_id = demo.employee_id;
    
-- RIGHT OUTER Join

select *
from employee_demographics AS dem
RIGHT JOIN employee_salary AS sal 
	 ON dem.employee_id = sal.employee_id;
     
SELECT sal.employee_id, demo.first_name, sal.salary, demo.age
FROM employee_demographics AS demo
RIGHT JOIN employee_salary AS sal
    ON demo.employee_id = sal.employee_id;
    
-- SELF Join

select *
from employee_salary AS emp1
JOIN employee_salary AS emp2
	ON emp1.employee_id + 1 = emp2.employee_id;

SELECT emp1.first_name AS Employee, emp2.first_name AS Coworker, emp1.dept_id  -- people who work in the same department.
FROM employee_salary emp1
JOIN employee_salary emp2
    ON emp1.dept_id = emp2.dept_id 
    AND emp1.employee_id != emp2.employee_id;
    
-- Multiple Joins

SELECT demo.first_name, demo.last_name, sal.salary, dept.department_name
FROM employee_demographics AS demo
JOIN employee_salary AS sal
    ON demo.employee_id = sal.employee_id
JOIN parks_departments AS dept
    ON sal.dept_id = dept.department_id;


-- UNION

select first_name, last_name, "Old Man" AS Label
from employee_demographics
where age >40 AND gender = "Male"
UNION       -- Remove Duplicates
select first_name, last_name, "Old Lady" AS Label
from employee_demographics
where age >40 AND gender = "Female"
UNION
select first_name, last_name, "Highly Earners" AS Label
from employee_salary
where salary > 70000
ORDER BY  first_name, last_name;

SELECT first_name, last_name 
FROM employee_demographics
UNION ALL      -- Keep Duplicates
SELECT first_name, last_name 
FROM employee_salary;

-- String Functions

-- 1. LENGTH()

select length("Chamika");

-- Find the length of each employee's full name
SELECT first_name, LENGTH(first_name) AS name_length
FROM employee_demographics;

SELECT first_name 
FROM employee_demographics 
WHERE LENGTH(first_name) > 5;

-- 2. UPPER() & LOWER()

select upper("kamal");
select lower("KAMAL");

-- Convert all first names to UPPERCASE
SELECT first_name, UPPER(first_name) AS upper_name
FROM employee_demographics;

-- Convert all last names to lowercase
SELECT last_name, LOWER(last_name) AS lower_name
FROM employee_demographics;

-- 3. TRIM(), LTRIM(), RTRIM()
-- Imagine someone accidentally typed '   Leslie   '
SELECT TRIM('   Leslie   ') AS trimmed_name;      -- Result: 'Leslie'
SELECT LTRIM('   Leslie   ') AS left_trimmed;     -- Result: 'Leslie   '
SELECT RTRIM('   Leslie   ') AS right_trimmed;    -- Result: '   Leslie'

-- 4. LEFT(), RIGHT()

-- Get the first 3 letters of each first name
SELECT first_name, LEFT(first_name, 3) AS first_3_letters
FROM employee_demographics;

-- Get the last 4 letters of each last name
SELECT last_name, RIGHT(last_name, 4) AS last_4_letters
FROM employee_demographics;

-- 5. SUBSTRING()

-- Grab 3 characters starting from position 2 of each first name
SELECT first_name, SUBSTRING(first_name, 2, 3) AS middle_letters
FROM employee_demographics;

-- Just grab everything from position 3 onward
SELECT first_name, SUBSTRING(first_name, 3) AS from_third_char
FROM employee_demographics;

-- 6. REPLACE()

-- Replace all occurrences of 'a' with '@' in first names
SELECT first_name, REPLACE(first_name, 'a', '@') AS modified_name
FROM employee_demographics;

-- Replace 'Director' with 'Manager' in occupations
SELECT occupation, REPLACE(occupation, 'Director', 'Manager') AS new_title
FROM employee_salary;

-- 7. CONCAT()

-- Combine first and last name into a full name
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM employee_demographics;

-- Create a fun description combining name and occupation
SELECT CONCAT(first_name, ' is a ', occupation) AS employee_info
FROM employee_salary;

SELECT CONCAT_WS(' - ', first_name, last_name, occupation) AS full_info
FROM employee_salary;

-- 8. LOCATE()

-- Find where the letter 'e' appears in each first name
SELECT first_name, LOCATE('e', first_name) AS position_of_e
FROM employee_demographics;

-- Find names that contain 'on'
SELECT first_name 
FROM employee_demographics 
WHERE LOCATE('on', first_name) > 0;

-- 9. REVERSE()

SELECT first_name, REVERSE(first_name) AS backwards_name
FROM employee_demographics;

SELECT 
    first_name,
    last_name,
    CONCAT(
        LOWER(LEFT(first_name, 1)),   -- First letter lowercase
        LOWER(last_name),              -- Full last name lowercase
        '@parks.gov'                   -- Domain
    ) AS email_address
FROM employee_demographics;

-- Case Statement

-- Age categories
SELECT first_name, last_name, age,
    CASE
        WHEN age < 30 THEN 'Young'
        WHEN age BETWEEN 30 AND 45 THEN 'Mid-Career'
        WHEN age > 45 THEN 'Senior'
        ELSE 'Unknown'
    END AS age_category
FROM employee_demographics;

-- salary labels
select first_name, last_name, salary,
CASE
	WHEN salary<50000 THEN salary*1.05
	WHEN salary >=50000 THEN salary*1.07
END AS New_salary,
CASE 
	When dept_id=6 THEN salary*0.1
END AS Bonus
from employee_salary;

SELECT first_name, last_name, salary,
    CASE
        WHEN salary > 70000 THEN 'High Earner'
        WHEN salary > 50000 THEN 'Mid Earner'
        ELSE 'Entry Level'
    END AS salary_level
FROM employee_salary;

-- Combining Multiple Conditions
SELECT first_name, last_name, gender, age,
    CASE
        WHEN gender = 'Female' AND age < 35 THEN 'Young Female'
        WHEN gender = 'Female' AND age >= 35 THEN 'Senior Female'
        WHEN gender = 'Male' AND age < 35 THEN 'Young Male'
        WHEN gender = 'Male' AND age >= 35 THEN 'Senior Male'
        ELSE 'Other'
    END AS demographic_group
FROM employee_demographics;

-- Using CASE in ORDER BY
SELECT first_name, last_name, salary
FROM employee_salary
ORDER BY 
    CASE
        WHEN salary > 70000 THEN 1
        WHEN salary > 50000 THEN 2
        ELSE 3
    END,
    salary DESC;
    
-- Using CASE with GROUP BY and Aggregates
SELECT 
    CASE
        WHEN age < 30 THEN 'Young'
        WHEN age BETWEEN 30 AND 45 THEN 'Mid-Career'
        WHEN age > 45 THEN 'Senior'
        ELSE 'Unknown'
    END AS age_category,
    COUNT(demo.employee_id) AS employee_count,
    AVG(salary) AS avg_salary
FROM employee_demographics AS demo
JOIN employee_salary AS sal
    ON demo.employee_id = sal.employee_id
GROUP BY age_category;

-- Creating Custom Flags
SELECT demo.first_name, demo.last_name, salary, age,
    CASE
        WHEN salary > 60000 AND age > 35 THEN 'Yes'
        ELSE 'No'
    END AS gets_bonus
FROM employee_demographics AS demo
JOIN employee_salary AS sal
    ON demo.employee_id = sal.employee_id;
     
     
-- Using CASE in WHERE Clause
SELECT first_name, last_name, dept_id, salary
FROM employee_salary
WHERE 
    CASE
        WHEN dept_id = 1 THEN salary > 60000
        WHEN dept_id = 3 THEN salary > 50000
        ELSE salary > 40000
    END;
    
-- Nested CASE Statements
SELECT demo.first_name, demo.last_name, salary, gender,
    CASE
        WHEN salary > 70000 THEN 
            CASE 
                WHEN gender = 'Female' THEN 'High-Earning Female'
                ELSE 'High-Earning Male'
            END
        ELSE 'Standard Earner'
    END AS category
FROM employee_demographics AS demo
JOIN employee_salary AS sal
    ON demo.employee_id = sal.employee_id;
    
-- Sub Queries in SQL
select *
from employee_demographics
where employee_id in
		( select employee_id
          from employee_salary
          where dept_id = 1);
          
select first_name, salary,
(select AVG(salary)
from employee_salary)
from employee_salary;

select gender, avg(age),max(age),min(age),count(age)
from employee_demographics
group by gender;

select *
from
(
	select gender, avg(age),max(age),min(age),count(age)
	from employee_demographics
	group by gender) As agg_table;
    
select gender,max(`MAX(age)`)
from
(
	select gender, avg(age),max(age),min(age),count(age)
	from employee_demographics
	group by gender) As agg_table
group by gender;

select max(max_age)
from
(
	select gender, 
    avg(age) As avg_age,
    max(age) As max_age,
    min(age) AS min_age,
    count(age)
	from employee_demographics
	group by gender) As agg_table;
    
--  Find employees who earn more than the average salary
SELECT first_name, last_name, salary
FROM employee_salary
WHERE salary > (SELECT AVG(salary) 
				FROM employee_salary);

-- Find employees in the same department as Leslie Knope
SELECT first_name, last_name, dept_id
FROM employee_salary
WHERE dept_id = (SELECT dept_id 
				FROM employee_salary 
                WHERE first_name = 'Leslie' AND last_name = 'Knope');
                
-- Find employees who work in departments where someone earns over 70000
SELECT first_name, last_name, dept_id
FROM employee_salary
WHERE dept_id IN (SELECT dept_id 
				  FROM employee_salary 
                  WHERE salary > 70000);
                  
-- Find employees who are NOT in high-earning departments
SELECT first_name, last_name, dept_id
FROM employee_salary
WHERE dept_id NOT IN (SELECT dept_id 
                      FROM employee_salary 
                      WHERE salary > 70000);
                      
-- Find the average salary by department, then find departments above the overall average
SELECT dept_id, avg_dept_salary
FROM (
    SELECT dept_id, AVG(salary) AS avg_dept_salary
    FROM employee_salary
    GROUP BY dept_id
) AS dept_avg
WHERE avg_dept_salary > (SELECT AVG(salary) FROM employee_salary);

-- Show each employee's salary and how it compares to the average
SELECT 
    first_name,
    last_name,
    salary,
    (SELECT AVG(salary) FROM employee_salary) AS company_avg,
    salary - (SELECT AVG(salary) FROM employee_salary) AS diff_from_avg
FROM employee_salary;

-- Find employees who earn more than the average salary in their department
SELECT first_name, last_name, dept_id, salary
FROM employee_salary AS emp1
WHERE salary > (
    SELECT AVG(salary)
    FROM employee_salary AS emp2
    WHERE emp1.dept_id = emp2.dept_id
);

-- Find the highest earner in each department
SELECT first_name, last_name, dept_id, salary
FROM employee_salary AS emp1
WHERE salary = (
    SELECT MAX(salary)
    FROM employee_salary AS emp2
    WHERE emp1.dept_id = emp2.dept_id
);

-- Find employees who have a matching record in the demographics table
SELECT first_name, last_name
FROM employee_salary AS sal
WHERE EXISTS (
    SELECT 1
    FROM employee_demographics AS demo
    WHERE demo.employee_id = sal.employee_id
);

-- Find departments that have no employees
SELECT department_name
FROM parks_departments AS dept
WHERE NOT EXISTS (
    SELECT 1
    FROM employee_salary AS sal
    WHERE sal.dept_id = dept.department_id
);

-- Find employees who earn more than at least one person in department 1
SELECT first_name, salary
FROM employee_salary
WHERE salary > ANY (SELECT salary FROM employee_salary WHERE dept_id = 1);

-- Find employees who earn more than everyone in department 1
SELECT first_name, salary
FROM employee_salary
WHERE salary > ALL (SELECT salary FROM employee_salary WHERE dept_id = 1);

-- Window Functions in SQL

SELECT * 
FROM employee_demographics;

-- first let's look at group by
SELECT gender, ROUND(AVG(salary),1)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
GROUP BY gender
;

-- now let's try doing something similar with a window function

SELECT dem.employee_id, dem.first_name, gender, salary,
AVG(salary) OVER()
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;

-- now we can add any columns and it works. We could get this exact same output with a subquery in the select statement, 
-- but window functions have a lot more functionality, let's take a look


-- if we use partition it's kind of like the group by except it doesn't roll up - 
-- it just partitions or breaks based on a column when doing the calculation

SELECT dem.employee_id, dem.first_name, gender, salary,
AVG(salary) OVER(PARTITION BY gender)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;


-- now if we wanted to see what the salaries were for genders we could do that by using sum, 
-- but also we could use order by to get a rolling total

SELECT dem.employee_id, dem.first_name, gender, salary,
SUM(salary) OVER(PARTITION BY gender ORDER BY employee_id)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;


-- Let's look at row_number rank and dense rank now

SELECT dem.employee_id, dem.first_name, gender, salary,
ROW_NUMBER() OVER(PARTITION BY gender)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;

-- let's  try ordering by salary so we can see the order of highest paid employees by gender
SELECT dem.employee_id, dem.first_name, gender, salary,
ROW_NUMBER() OVER(PARTITION BY gender ORDER BY salary desc)
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;

-- let's compare this to rank
SELECT dem.employee_id, dem.first_name, gender, salary,
ROW_NUMBER() OVER(PARTITION BY gender ORDER BY salary desc) row_num,
Rank() OVER(PARTITION BY gender ORDER BY salary desc) rank_1 
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;

-- notice rank repeats on tom ad jerry at 5, but then skips 6 to go to 7 -- this goes based off positional rank


-- let's compare this to dense rank
SELECT dem.employee_id, dem.first_name, gender, salary,
ROW_NUMBER() OVER(PARTITION BY gender ORDER BY salary desc) row_num,
Rank() OVER(PARTITION BY gender ORDER BY salary desc) rank_1,
dense_rank() OVER(PARTITION BY gender ORDER BY salary desc) dense_rank_2 -- this is numerically ordered instead of positional like rank
FROM employee_demographics dem
JOIN employee_salary sal
	ON dem.employee_id = sal.employee_id
;

-- Divide employees into 4 salary quartiles
SELECT first_name, salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS quartile
FROM employee_salary;

-- Compare each employee's salary to the previous employee's salary
SELECT first_name, salary,
    LAG(salary) OVER (ORDER BY salary) AS previous_salary,
    salary - LAG(salary) OVER (ORDER BY salary) AS diff_from_previous
FROM employee_salary;

-- Compare salary to the next higher earner
SELECT first_name, salary,
    LEAD(salary) OVER (ORDER BY salary) AS next_higher_salary,
    LEAD(salary) OVER (ORDER BY salary) - salary AS diff_to_next
FROM employee_salary;

-- Running total of salaries (ordered by employee_id)
SELECT first_name, salary,
    SUM(salary) OVER (ORDER BY employee_id) AS running_total
FROM employee_salary;

-- Total salary per department (without collapsing rows)
SELECT first_name, dept_id, salary,
    SUM(salary) OVER (PARTITION BY dept_id) AS dept_total_salary,
    AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg_salary,
    COUNT(*) OVER (PARTITION BY dept_id) AS dept_employee_count
FROM employee_salary;

-- Find the Top Earner in Each Department
WITH RankedSalaries AS (
    SELECT first_name, last_name, dept_id, salary,
        ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rank_num
    FROM employee_salary
)
SELECT first_name, last_name, dept_id, salary
FROM RankedSalaries
WHERE rank_num = 1;

WITH RankedSalaries AS (
    SELECT first_name, last_name, dept_id, salary,
        RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rank_num
    FROM employee_salary
)
SELECT first_name, last_name, dept_id, salary
FROM RankedSalaries
WHERE rank_num = 1;

