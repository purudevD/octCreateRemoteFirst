-- CURSOR work in POSTGRESQL 
-- TRIGGER


SELECT * FROM employee_revised LIMIT 10;

-- FUNCTIONS Create a cursor inside the body of a function
--

-- Cursor solve mid level difficulty question using cursor

-- function revise / functions return table

-- use functions and cursors together

CREATE OR REPLACE FUNCTION fn_show_first_record()
RETURNS VOID
			AS
			$$
				DECLARE
						cur_t REFCURSOR;
						trow employee_revised%rowtype;
				BEGIN
						RAISE NOTICE 'Start Cursor';
						OPEN cur_t
						FOR SELECT * FROM employee_revised order by SALARY DESC;
						-- This is the step where we are traversing over the rows
						FETCH FIRST FROM cur_t INTO trow;
						CLOSE cur_t;
						RAISE NOTICE 'Closed Cursor';
						RAISE NOTICE 'First row = % % %',trow.emp_name,
															trow.emp_dept,
															trow.salary;
						
				END;

			$$
			language 'plpgsql'
			
SELECT * FROM fn_show_first_record();




CREATE OR REPLACE FUNCTION fn_show_first_record()
RETURNS VOID
			AS
			$$
				DECLARE
						cur_t REFCURSOR;
						trow employee_revised%rowtype;
				BEGIN
						--RAISE NOTICE 'Start Cursor';
						OPEN cur_t
						FOR SELECT * FROM employee_revised;
						-- This is the step where we are traversing over the rows
						FETCH NEXT FROM cur_t INTO trow;
						RAISE NOTICE 'First row = % % %',trow.emp_name,
															trow.emp_dept,
															trow.salary;

						FETCH NEXT FROM cur_t INTO trow;
						RAISE NOTICE 'Second row = % % %',trow.emp_name,
															trow.emp_dept,
															trow.salary;	

						FETCH NEXT FROM cur_t INTO trow;
						RAISE NOTICE 'Third row = % % %',trow.emp_name,
															trow.emp_dept,
															trow.salary;	
						CLOSE cur_t;
						--RAISE NOTICE 'Closed Cursor';
						
				END;

			$$
			language 'plpgsql'

SELECT * FROM fn_show_first_record();




-- first guy to join the web dev department on Monday will get a fix salary 100000
-- every other after this guy who joins will monday will get a 1% increment on the base salary of 100000

-- Amit Monday 2nd June --- 100000 * (100 + 0 )/100
-- Bhibhu Tuesday 3rd June *
-- Ajay Monday 28th July -- 100000 * (100 + 1 )/100
-- Amar Wednes 20th July
-- Rakesh Monday 4th August -- 100000 * (100 + 2 )/100

-- 333 , 219 , 215 , 384 , 320 
DO
	$$
		DECLARE
				c_1 REFCURSOR;
				trow employee_revised%rowtype;
				counter_val INT = 0;
		BEGIN
			OPEN c_1 FOR
				SELECT * FROM employee_revised
				WHERE
					emp_dept = 'Dev' -- this department name is a hard coded value
				ORDER BY doj;

			LOOP

					FETCH NEXT FROM c_1 INTO trow;

					-- special variable FOUND to see if row was fetch
					-- found is true when is fetched
					-- found is false when the row has not been fetched
					-- reach the end of the dataset the row is not fetch, found = False
					-- check the value of found
					-- and when found == false we exit the loop
					
					RAISE NOTICE 'Found = %', FOUND;
					-- Break the loop, come out of the loop when the FOUND is False
					EXIT WHEN NOT FOUND;

					-- check the day the employee joined is a monday
					IF EXTRACT(dow FROM trow.doj) = 1 THEN
						UPDATE employee_revised
						SET salary = 
						CEIL(100000 + ((100.00 + counter_val) /100.00))
						WHERE
							emp_id = trow.emp_id;
						counter_val = counter_val + 1;
						RAISE NOTICE 'Incresed salary of % % to %', trow.emp_id,
																	trow.emp_name,
																	trow.salary;
					END IF;
			END LOOP;
			CLOSE c_1;
		END;
	$$

-- requirement is to write this cursor inside a function so that the user
-- can pass the name of department, and the base salary as input parameter
SELECT inn_qur_1.*, 
	CEIL(100000 * ((100.0000 + inn_qur_1.doj_row_number -1)/100.000)) AS updated_salary
FROM
(
SELECT ROW_NUMBER() over(ORDER BY doj ASC) AS doj_row_number,
* FROM employee_revised
WHERE
	emp_dept = 'Reporting'
AND
	EXTRACT(dow FROM doj) = 1
) AS inn_qur_1;


-- Different ways in which we can traverse a cursor

CREATE OR REPLACE FUNCTION fn_use_cursor()
RETURNS VOID
			AS
			$$
				DECLARE
					c_1 REFCURSOR;
					trow employee_revised%rowtype;
				BEGIN

						OPEN c_1 FOR
								SELECT * FROM employee_revised WHERE
								emp_dept = 'Dev'
									ORDER BY salary DESC;
						MOVE RELATIVE 3 FROM c_1;
						FETCH FROM c_1 INTO trow;

						RAISE NOTICE 'Row emp_id = % emp_name = %', trow.emp_id,
																	trow.emp_name;

						MOVE RELATIVE 2 FROM c_1;
						FETCH FROM c_1 INTO trow;

						RAISE NOTICE 'Row emp_id (331) = % emp_name (Ash) = %', trow.emp_id,
																	trow.emp_name;

						CLOSE c_1;
								
				END;
			$$
			language 'plpgsql'

SELECT * FROM fn_use_cursor()

SELECT * FROM employee_revised ORDER BY doj ;

-- use cursor to calculate running total
--OPEN c_1 FOR SELECT * FROM employee_revised ORDER BY DOJ
-- DECLARE t_row employee_revised%rowtype;
-- FETCH NEXT FROM c_1 INTO t_row
-- how to maintain the running total
-- DECLARE V_running_total INT = 0;
-- EXIT WHEN NOT FOUND, TO Check if you have reached the end of the dataset
-- and no row was fetched
-- for every fetch next the  v_running_total = v_running_total  + t_row.salary %
-- update the new column called running total


CREATE OR REPLACE FUNCTION fn_update_running_total()
RETURNS VOID
			AS
			$$
				DECLARE
						cur_t REFCURSOR;
						trow employee_revised%rowtype;
						running_total INT = 0;
				BEGIN
						--RAISE NOTICE 'Start Cursor';
						OPEN cur_t
						FOR SELECT * FROM employee_revised order by doj ASC LIMIT 3;
						-- This is the step where we are traversing over the rows
						LOOP
								FETCH NEXT FROM cur_t INTO trow;
								-- Check if you have reached the end of the cursor
								EXIT WHEN NOT FOUND;
								running_total = running_total + trow.salary;
								-- update the column running total from the
								--employee_revised where emp_id = trow.emp_id;
								RAISE NOTICE running_total;
						END LOOP;
						
						CLOSE cur_t;
						--RAISE NOTICE 'Closed Cursor';
						--RAISE NOTICE 'First row = % % %',trow.emp_name, trow.emp_dept, trow.salary;	
				END;
			$$
			language 'plpgsql'

-- traverse the table from the last row to the first row
CREATE OR REPLACE FUNCTION fn_traverse_reverse()
RETURNS VOID
	AS
		$$
			DECLARE
					c_1 REFCURSOR;
					trow employee_revised%rowtype;
			BEGIN
					OPEN c_1 SCROLL FOR SELECT * FROM employee_revised
										WHERE
										emp_dept = 'Dev'
										ORDER BY salary ASC;
					-- FETCH ATLEAST THE LAST ROW into trow so that the RAISE NOTICE Can work
					FETCH LAST FROM c_1  INTO trow;
					LOOP
						EXIT WHEN NOT FOUND;
						
						-- print the values from the previous fetch prior
						RAISE NOTICE 'Previous row data % % %',
																	trow.emp_name,
																	trow.emp_dept,
																	trow.salary;
						FETCH PRIOR FROM c_1 INTO trow;
						
					END LOOP;
			END;
		$$
		language 'plpgsql'

SELECT * FROM fn_traverse_reverse();


-- Tuesday -- TRIGGER
-- Wednesday GIT
-- THRUSDAY GIT
-- CONCLUDE THE SQL CLASS -- ( INDEX, Increase performance in Query )
