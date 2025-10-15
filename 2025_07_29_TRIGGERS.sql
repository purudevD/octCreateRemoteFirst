
SELECT * FROM employee_revised;

SELECT inn_q_1.emp_name, inn_q_1.emp_dept, inn_q_1.salary, inn_q_1.avg_sal_comp
FROM
(
SELECT 	employee_revised.emp_name,
		employee_revised.emp_dept,
		employee_revised.salary,
		CEIL(AVG(employee_revised.salary) OVER()) as avg_sal_comp

	
FROM
	employee_revised 
WHERE
		employee_revised.emp_dept = 'Devops'
) AS inn_q_1
WHERE
inn_q_1.salary > inn_q_1.avg_sal_comp;

-- pass a second input , the second input will be employee who earn more than avg of dept
-- pass a flag that gives employee who earns less than the avg salary of the department
-- 'A' employee who earn above the average salary
-- 'B' employee who earn below the average salary
DROP FUNCTION IF EXISTS fn_get_above_avg_emp;
CREATE OR REPLACE FUNCTION fn_get_above_avg_emp(p_emp_department_name VARCHAR, data_flag CHAR(1))
RETURNS TABLE
		(
				employee_name VARCHAR(100),
				employee_dept VARCHAR(100),
				employee_salary NUMERIC,
				avg_department_salary NUMERIC
		)
		AS
		$$
			BEGIN
				--- RETURNS is of type table
				--- the query should use the table alias
				RETURN QUERY
				SELECT inn_q_1.emp_name, inn_q_1.emp_dept, 
				CAST(inn_q_1.salary AS NUMERIC) AS salary, 
				CAST(inn_q_1.avg_sal_comp AS NUMERIC) AS avg_sal_comp
				FROM
				(
				SELECT 	employee_revised.emp_name,
				employee_revised.emp_dept,
				employee_revised.salary,
				CEIL(AVG(employee_revised.salary) OVER()) as avg_sal_comp
				FROM
				employee_revised 
				WHERE
					employee_revised.emp_dept = p_emp_department_name
				) AS inn_q_1
				WHERE
				inn_q_1.salary > inn_q_1.avg_sal_comp;
			END;
		$$
		LANGUAGE 'plpgsql'

SELECT *  FROM fn_get_above_avg_emp('Dev') ORDER BY employee_salary ASC;

-- pass a second input , the second input will be employee who earn more than avg of dept
-- pass a flag that gives employee who earns less than the avg salary of the department
-- 'A' employee who earn above the average salary
-- 'B' employee who earn below the average salary

-- Explore a concept called as TEMP TABLES;


-- TRIGGERS
-- DML (Data Modification Language )
-- Audit log



CREATE TABLE item_revised
(
	item_id INT NOT NULL PRIMARY KEY,
	item_name VARCHAR(100) NOT NULL, -- Battery
	price INT
);



INSERT INTO item_revised
VALUES
(1, 'HP Monitor', 6500),
(2, 'Asus MotherBoard', 18500),
(3, 'NVDIA Graphics Card', 16500),
(4, 'HP SSD', 9500),
(5, 'Logitech 16GB RAM', 5500),
(6, 'COMPAQ Printer', NULL),
(7, 'Mouse', NULL);

SELECT * FROM item_revised;

CREATE TYPE operation_enum AS ENUM ('Insert', 'Delete', 'Update');


DROP TABLE item_audit;
CREATE TABLE item_audit
(
	item_audit_id INT NOT NULL PRIMARY KEY,
	item_id INT NOT NULL,
	item_name VARCHAR(100) NOT NULL,
	price INT,
	operation operation_enum NOT NULL,
	operation_ts TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	user_id VARCHAR(100) NOT NULL
);

SELECT  COALESCE(MAX(item_audit_id),  0 )  + 1 FROM  item_audit;

-- > INSERT/ UPDATE/ DELETE -- > TRIGGER -- > CALL FUNCTION -- > item_audit insert

-- create the function that the trigger will call (EXECUTE)

 CREATE OR REPLACE FUNCTION fn_populate_item_audit()
 RETURNS TRIGGER
 AS
 	$$
		BEGIN
				IF (TG_OP = 'UPDATE') THEN
					INSERT INTO item_audit
					(item_audit_id, item_id, item_name, price, operation, user_id)
					VALUES
					(
						(SELECT COALESCE(MAX(item_audit_id),  0 )  + 1 FROM  item_audit),
						OLD.item_id,
						OLD.item_name,
						OLD.price,
						'Update',
						current_user
					);
						
				ELSIF (TG_OP = 'INSERT') THEN
						INSERT INTO item_audit
						(item_audit_id, item_id, item_name, price, operation, user_id)
						VALUES
						(
							(SELECT COALESCE(MAX(item_audit_id),  0 )  + 1 
							FROM  item_audit),
							NEW.item_id,
							NEW.item_name,
							NEW.price,
							'Insert',
							current_user
					);

				ELSIF (TG_OP = 'DELETE') THEN
					INSERT INTO item_audit
					(item_audit_id, item_id, item_name, price, operation, user_id)
					VALUES
					(
						(SELECT COALESCE(MAX(item_audit_id),  0 )  + 1 FROM  item_audit),
						OLD.item_id,
						OLD.item_name,
						OLD.price,
						'Delete',
						current_user
					);

				END IF;
				RETURN NULL;
		END;
	$$
	LANGUAGE 'plpgsql'

	
CREATE TRIGGER item_revised_audit_logs_tg
AFTER INSERT OR UPDATE OR DELETE ON item_revised
FOR EACH ROW
EXECUTE FUNCTION fn_populate_item_audit();

SELECT * FROM item_revised;

UPDATE item_revised
SET price = 15000
WHERE
item_name LIKE '%COMPAQ%';

SELECT * FROM item_audit;


UPDATE item_revised
SET price = 18000
WHERE
item_name LIKE '%COMPAQ%';


SELECT * FROM item_audit
WHERE item_id = 6
ORDER BY 
operation_ts ASC;

DELETE FROM item_revised
WHERE
price IS NULL;



INSERT INTO   item_revised VALUES (7, 'BlueTooth Speaker', 22000); -->  1 record item_audit


-- transaction

-- start event
INSERT INTO   item_revised VALUES (7, 'BlueTooth Speaker', 22000);
-- 1 record is insert into item_audit
-- end event

CREATE TABLE bank_acc
(
	acc_id SERIAL NOT NULL PRIMARY KEY,
	person_name VARCHAR(100),
	balance INT NOT NULL CHECK (balance between 0 and 10000)
);

INSERT INTO bank_acc
(person_name, balance)
VALUES
('Amit', 3000), -- 1
('Rajeev', 2000), -- 2
('Vijay', 30000); -- 3

SELECT * FROM bank_acc;

-- serial comeback to this

INSERT INTO bank_acc
(person_name, balance)
VALUES
('Amit', 3000),
('Rajeev', 2000);



UPDATE bank_acc SET balance = balance - 500 WHERE person_name = 'Amit';
UPDATE bank_acc SET balance = balance + 500 WHERE person_name = 'Rajeev';

SELECT *
FROM
bank_acc;




BEGIN TRANSACTION; -- this is an tranaction
	UPDATE bank_acc SET balance = balance + 500 WHERE acc_id = 4;


	UPDATE bank_acc SET balance = balance  - 500  WHERE person_name = 'Rajeev';
COMMIT transaction ;


SELECT * FROM bank_acc

SELECT * FROM bank_acc

-- The code that was discussed in class is correct
-- since we are simulating code that will be run from a backend service like a Python code
-- each  of the below lines should be run one by one and not together
-- when we run each statement one by one we can see the rollback happening
-- till the SAVEPOINT correct_data_inserted 
BEGIN TRANSACTION;
DROP TABLE IF EXISTS dummy_table_tran;

CREATE TABLE dummy_table_tran
(p_id INT  PRIMARY KEY, p_name VARCHAR(100), p_age INT);

INSERT INTO dummy_table_tran
VALUES
(1, 'Akhil', 28),
(2, 'ANihil', 38),
(3, 'Anil', 48);

SAVEPOINT correct_data_inserted;
-- You think that this is a risky command

INSERT INTO dummy_table_tran
VALUES
(1, 'Ravi', 25);


UPDATE dummy_table_tran
SET p_age = 49
WHERE
p_name = 'Ravi';

ROLLBACK TO SAVEPOINT correct_data_inserted;
COMMIT TRANSACTION; -- save the changes to the database

SELECT * FROM dummy_table_tran;
