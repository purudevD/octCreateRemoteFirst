--write a function that will convert farenheit to degree celcius
-- TEMP_F WILL be the tempreture in degree celcius
-- 100 85.75
CREATE OR REPLACE FUNCTION fn_farenheit_celcius(temp_f NUMERIC)
	RETURNS NUMERIC
	LANGUAGE plpgsql
	AS
		$$
			DECLARE v_temp_celcius NUMERIC; -- It will hold the value of temp in degree celcius
			BEGIN
				v_temp_celcius = ((temp_f - 32.0) * (5.0/9.0));
				RETURN ROUND(v_temp_celcius, 2);
			END;
		$$

-- use the function
SELECT fn_farenheit_celcius(0);


CREATE OR REPLACE FUNCTION fn_farenheit_celcius(temp_f NUMERIC)
	RETURNS NUMERIC
	LANGUAGE plpgsql
	AS
		$$
			DECLARE  -- It will hold the value of temp in degree celcius
			BEGIN
				
				RETURN 
			END;
		$$

		SELECT PI();


ALTER TABLE  employee_revised DROP COLUMN salary_class;


SELECT * FROM employee_revised LIMIT 10;


-- I will pass a date range and between the date range I will get the name
-- of the employee who earns the highest salary in that datae range


SELECT * FROM employee_revised
WHERE doj BETWEEN DATE '2018-01-01' AND '2020-01-01'
ORDER BY salary DESC;

WITH employee_max_sal
AS
(
SELECT *, MAX(salary) OVER()  AS max_salary_val
FROM
employee_revised
WHERE doj BETWEEN DATE '2018-01-01' AND '2020-01-01'
)

SELECT emp_name 
FROM
employee_max_sal
WHERE
salary = max_salary_val;


CREATE OR REPLACE FUNCTION fn_get_employee_max_sal(start_date DATE,
													end_date DATE)
	RETURNS VARCHAR(100)
	LANGUAGE plpgsql
	AS
		$$
			DECLARE  -- It will hold the value of temp in degree celcius
					v_employee_name VARCHAR(100);
			BEGIN
					
			WITH employee_max_sal
				AS
				(
				SELECT *, MAX(salary) OVER()  AS max_salary_val
				FROM
				employee_revised
				WHERE
				doj BETWEEN 
					start_date AND end_date
				)

				-- SELECTING THE employee name who got the highest
				-- salary within a date range

				-- There is only going to be one employee who earns the max salary
				-- within the date range

				-- we will store the name of this employee in a variable v_employee_name

				-- How to we store the name of the employee in a variable
				-- select emp_name into variable_name
				SELECT emp_name
				INTO v_employee_name
				FROM
				employee_max_sal
				WHERE
				salary = max_salary_val;

				RETURN v_employee_name;
			END;
		$$




SELECT fn_get_employee_max_sal(DATE '2014-01-01', DATE'2017-01-01');



	WITH employee_max_sal
				AS
				(
				SELECT *, 
				DENSE_RANK() OVER(ORDER BY salary DESC)  AS rank_salary_val
				FROM
				employee_revised
				WHERE
				doj BETWEEN 
					DATE '2018-01-01' AND DATE '2020-01-01'
				)

				-- SELECTING THE employee name who got the highest
				-- salary within a date range

				-- There is only going to be one employee who earns the max salary
				-- within the date range

				-- we will store the name of this employee in a variable v_employee_name

				-- How to we store the name of the employee in a variable
				-- select emp_name into variable_name
				SELECT emp_name
				
				FROM
				employee_max_sal
				WHERE
				rank_salary_val = 5;

CREATE OR REPLACE FUNCTION fn_get_employee_rank_sal(start_date DATE,
													end_date DATE,
													rank_value NUMERIC)
	RETURNS VARCHAR(100)
	LANGUAGE plpgsql
	AS
		$$
			DECLARE  -- It will hold the value of temp in degree celcius
					v_employee_name VARCHAR(100);
			BEGIN
					
			WITH employee_rank_sal
				AS
				(
				SELECT *, 
				DENSE_RANK()  OVER(ORDER BY salary DESC)  AS rank_salary_val
				FROM
				employee_revised
				WHERE
				doj BETWEEN 
					start_date AND end_date
				)

				-- SELECTING THE employee name who got the highest
				-- salary within a date range

				-- There is only going to be one employee who earns the max salary
				-- within the date range

				-- we will store the name of this employee in a variable v_employee_name

				-- How to we store the name of the employee in a variable
				-- select emp_name into variable_name
				SELECT emp_name
				INTO v_employee_name
				FROM
				employee_rank_sal
				WHERE
				rank_salary_val = rank_value ;

				RETURN v_employee_name;
			END;
		$$
SELECT fn_get_employee_rank_sal(DATE '2015-01-01', '2020-01-01', 10);

-- Homework
-- write a function but pass the department and the date range
-- and you have to return the name of the employee who earns the MAX salary in that department
-- within the date range?



-- Homework
--  write a function but pass the department and the date range
-- and you have to return the name of the employee who earns the MIN salary in that department
-- within the date range?



-- Homework
--  write a function but pass the department  name 
-- and you have to return the name of the employee who earns A SALARY Closest
-- to the Average salary of the department


-- Homework
-- write a function but pass the department and the start date and end date and the nth Value
-- and you have to return the name of the employee who earns the nth highest salary
-- within the department and whose date of joining is between start date and end date
-- and the value of n will be passed as an input parameter
