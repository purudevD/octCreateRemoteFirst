--
-- positional arguments $1, $2

CREATE OR REPLACE FUNCTION fn_get_max_sal(varchar)
RETURNS NUMERIC
	AS
	$$
		DECLARE
			v_max_sal NUMERIC;
		BEGIN
			SELECT MAX(salary) INTO v_max_sal
			FROM employee_revised
			WHERE
				emp_dept = $1;

			RETURN v_max_sal;
		END;

	$$
	LANGUAGE 'plpgsql';
	

SELECT fn_get_max_sal('Dev');

CREATE OR REPLACE FUNCTION fn_get_max_sal(varchar)
RETURNS NUMERIC
	AS
	$$
		DECLARE
			v_department_name ALIAS FOR $1;
			v_max_sal NUMERIC;
		BEGIN
			SELECT MAX(salary) INTO v_max_sal
			FROM employee_revised
			WHERE
				emp_dept = v_department_name;

			RETURN v_max_sal;
		END;

	$$
	LANGUAGE 'plpgsql';

	CREATE  OR REPLACE FUNCTION fn_get_full_name(firstname VARCHAR,
													lastname VARCHAR)
	RETURNS VARCHAR
	AS
	$body$
		DECLARE
			v_return_val VARCHAR;
		BEGIN
				IF firstname IS NULL AND lastname IS NULL THEN
					v_return_val = NULL;
				ELSIF firstname IS  NOT NULL AND lastname IS NULL THEN
					v_return_val = firstname;
				ELSIF firstname IS NULL AND lastname IS  NOT NULL THEN
					v_return_val = lastname;
				ELSE
					v_return_val = CONCAT(firstname, ' ' , lastname);
				END IF;
				RETURN initCap(v_return_val);
		END;
	$body$
	language "plpgsql";


	SELECT fn_get_full_name(NULL, NULL);

	SELECT fn_get_full_name('Bengaluru', NULL);
	SELECT fn_get_full_name(NULL, 'India');
	SELECT fn_get_full_name('Bengaluru', 'India');




	CREATE OR REPLACE FUNCTION fn_max_val(NUMERIC[])
	RETURNS NUMERIC
	AS
	$body$
		DECLARE
			v_array_numbers ALIAS FOR $1; -- -- [10, 20, 49, 59, 2, 33]
			v_value numeric;
			v_max_temp_value NUMERIC;
		BEGIN

			FOREACH v_value IN ARRAY v_array_numbers -- v_value =33
				LOOP
					IF v_max_temp_value IS NULL THEN
						v_max_temp_value = v_value; -- 10
					ELSE
							IF v_value > v_max_temp_value THEN
									v_max_temp_value = v_value; -- 59
							END IF;
									
					END IF;
				END LOOP;
			RETURN v_max_temp_value;

		END;

	$body$
	LANGUAGE 'plpgsql';


SELECT fn_max_val(ARRAY[10, 454,  20, 30, 49, 59, 2, 33]);





	CREATE OR REPLACE FUNCTION fn_max_val(NUMERIC[])
	RETURNS NUMERIC
	AS
	$body$
		DECLARE
			v_array_numbers ALIAS FOR $1; -- -- [10, 20, 49, 59, 2, 33]
			v_value numeric;
			v_max_temp_value NUMERIC;
		BEGIN

			FOREACH v_value IN ARRAY v_array_numbers -- v_value =33
				LOOP
					IF v_max_temp_value IS NULL THEN
						v_max_temp_value = v_value; -- 10
					ELSE
							IF v_value > v_max_temp_value THEN
									v_max_temp_value = v_value; -- 59
							END IF;
									
					END IF;
				END LOOP;
			RETURN v_max_temp_value;
		END;
	$body$
	LANGUAGE 'plpgsql';

-- How does a function return a table?

SELECT emp_dept, MAX(salary), MIN(salary), AVG(salary), COUNT(*)
FROM
employee_revised
WHERE
	emp_dept = 'Dev'
GROUP BY 
emp_dept;


CREATE OR REPLACE FUNCTION
			fn_get_dept_summary(department_name VARCHAR)
RETURNS TABLE
	(
			employee_department_name VARCHAR(20),
			max_salary INTEGER,
			min_salary INTEGER,
			avg_salary NUMERIC,
			employee_count BIGINT
	)
	AS
	$$
			
			BEGIN
					RETURN QUERY
						
					SELECT emp_dept,
							MAX(salary) AS max_salary_dept,
							MIN(salary) AS min_salary_dept,
							AVG(salary) AS avg_salary_dept,
							COUNT(*) AS total_emp_count
				FROM
					employee_revised
				WHERE
					emp_dept =  department_name
			GROUP BY 
					emp_dept;
			END;
	$$
	language "plpgsql";


SELECT * FROM fn_get_dept_summary('Dev');

CREATE TABLE friend_info
(
	friend_id SERIAL PRIMARY KEY,
	friend_name VARCHAR(30) NOT NULL,
	gender CHAR(1) NOT NULL
);

INSERT INTO friend_info
(friend_name, gender)
VALUES
('Amit', 'M'),
('Deepika', 'F');

SELECT * FROM friend_info;

CREATE TYPE gender_type  AS ENUM ('M', 'F');

ALTER TABLE friend_info
ALTER COLUMN gender TYPE gender_type USING gender::gender_type; 


INSERT INTO friend_info
(friend_name, gender)
VALUES
('Amit', 'M'),
('Deepika', 'S');


-- DDL ALTER
ALTER TABLE friend_info  ADD COLUMN day_of_week VARCHAR(20);


SELECT * FROM friend_info;

UPDATE friend_info
SET day_of_week = 'Tuesday'
WHERE
day_of_week IS NULL;

ALTER TABLE friend_info ALTER COLUMN day_of_week SET NOT NULL;

ALTER TABLE friend_info RENAME COLUMN day_of_week TO meeting_day;

SELECT * FROM friend_info;

ALTER TABLE friend_info DROP COLUMN meeting_day;


--- materialized views ( Materialized view using Python as backend)


-- SUBQUERY TO UPDATE?
SELECT * FROM employee_revised;

ALTER TABLE employee_revised ADD COLUMN salary_class VARCHAR(40);



-- Use the windows function to solve the above problem

UPDATE  employee_revised
SET    salary_class = inn_q_2_temp.sal_c_temp
FROM
(
SELECT * ,
		CASE
			WHEN salary > avg_salary THEN 'Above AVG'
			ELSE 'Below AVG'
		END  AS sal_c_temp
		FROM 
(
	SELECT employee_revised.emp_id,
			employee_revised.salary,
		AVG(salary) OVER (PARTITION BY emp_dept) AS avg_salary
	FROM employee_revised
) AS inn_q_temp	
) AS inn_q_2_temp
WHERE
employee_revised.emp_id = inn_q_2_temp.emp_id;

SELECT * FROM employee_revised LIMIT 10;

--- DATE AND TIME FUNCTION

SELECT  EXTRACT(YEAR FROM NOW()),
		EXTRACT(MONTH FROM NOW()),;


SELECT NOW() + INTERVAL '10 days';

-- first day of the month
SELECT DATE_TRUNC('MONTH', (DATE_TRUNC('MONTH', TIMESTAMP '2025-01-31') + INTERVAL '32 DAYS')) 
	- INTERVAL '1 DAYS';

SELECT DATE_TRUNC('MONTH', NOW()) + INTERVAL '1 MONTHS' - INTERVAL '1 DAYS';

SELECT DATE_TRUNC('DAY', NOW());