-- 3 normal forms 1nf, 2nf, 3nf, BC 3nf

CREATE TABLE IF NOT EXISTS project_info
(
	project_name VARCHAR(100)
);

INSERT INTO project_info(project_name)VALUES('SAP-Hana-Migration');

SELECT * FROM project_info;


-- ALTER THE table and I want to add a column to an existing
ALTER TABLE project_info
ADD COLUMN budget INT ;

-- Rename the column and give it a name like proj_budget
ALTER TABLE project_info
RENAME budget TO proj_budget;

ALTER TABLE project_info
ALTER COLUMN proj_budget SET DATA TYPE BIGINT;

-- DROP THE COLUMN
ALTER TABLE project_info
DROP COLUMN budget;

SELECT * FROM project_info;



-- DDL -Defining the structure that will hold the data
-- The table is a structure that holds the data

-- difference between VARCHAR and TEXT

INSERT INTO project_info
(project_name) VALUES('Data Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project Internal')


ALTER TABLE project_info
ALTER COLUMN project_name SET DATA TYPE TEXT; -- BLOB  is equivalent to TEXT



INSERT INTO project_info
(project_name) VALUES('Data Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project InternalData Migration Project Internal');


ALTER TABLE project_info
ADD proj_loc CHAR(2);

UPDATE project_info
SET proj_loc = 'IN';

SELECT * FROM project_info;

DELETE FROM project_info
WHERE
project_name LIKE 'Data Mig%';


--I##
UPDATE project_info
SET proj_loc = 'I' ;



ALTER TABLE project_info
ADD COLUMN proj_desc VARCHAR(200);

INSERT INTO project_info
(project_name, proj_loc, proj_desc)
VALUES
(NULL, NULL, NULL);

SELECT * FROM project_info;

DELETE FROM project_info WHERE project_name IS NULL;

-- Constraints -- Add constraints later 

ALTER TABLE project_info
ALTER COLUMN project_name SET NOT NULL;



-- This line will fail because the constraint not null has been applied to the project_name column
INSERT INTO project_info
(project_name, proj_loc, proj_desc)
VALUES
(NULL, NULL, NULL);

-- drop the null check

ALTER TABLE project_info
ALTER COLUMN project_name DROP NOT NULL;


-- Create a column is_billable TRUE or FALSE
ALTER TABLE project_info
ADD COLUMN is_billable BOOLEAN;

SELECT * FROM project_info;

UPDATE project_info
SET is_billable = TRUE; -- TRUE , FALSE  # 1 0 

SELECT * FROM project_info;

-- create a row of data and the person entering the data does not mention
-- about the is_billable the value by default should be TRUE
ALTER TABLE  project_info
ALTER  COLUMN is_billable SET DEFAULT TRUE;

INSERT INTO project_info
(project_name, proj_loc, proj_desc)
VALUES
('MongoDB Integration', 'IN', 'Data Engg');

-- This code will throw an error because the second row does not have the value
-- is_billable
INSERT INTO project_info
(project_name, proj_loc, proj_desc, is_billable)
VALUES
('SQL SERVER Integration', 'IN', 'Data Engg', TRUE),
('SPARK Integration', 'IN', 'Data Engg'),;


ALTER TABLE project_info
ADD COLUMN number_emp INT ;


SELECT * FROM project_info;

UPDATE project_info
SET number_emp  = COALESCE(number_emp, 0) + 1
WHERE
project_name = 'SAP-Hana-Migration';

ALTER TABLE project_info
ALTER COLUMN number_emp SET DEFAULT 0;



ALTER TABLE project_info ADD COLUMN proj_id INT ;

UPDATE project_info
SET proj_id  = 1
WHERE
project_name = 'SAP-Hana-Migration';


UPDATE project_info
SET proj_id  = 2
WHERE
project_name != 'SAP-Hana-Migration';


explain SELECT * FROM project_info WHERE proj_id = 1;


ALTER TABLE project_info ADD PRIMARY KEY (proj_id);

-- 1st Normal form
-- Rule 1 >> every row of data should be uniquely identified (PK)
-- Rule 2 >> each column should have ATOMIC data


ALTER TABLE project_info ADD COLUMN client_contact TEXT ;

UPDATE project_info
SET client_contact = 'Aditi, Ramana, Sudeep';


SELECT * FROM project_info
WHERE client_contact LIKE '%Aditi%';



ALTER TABLE project_info  ADD COLUMN client_address TEXT ;

UPDATE project_info
SET client_address = 'Delhi, India';


SELECT * FROM project_info;

-- ONE PROJECT multiple CLIENT CONTACT
-- One client contact multiple project
-- n :n mapping, many to many mapping
-- junction table

CREATE TABLE contacts_t
(
	contact_id SERIAL NOT NULL PRIMARY KEY,
	contact_name VARCHAR(100) NOT NULL
);

INSERT INTO contacts_t
(contact_name)
VALUES
('Aditi'), ('Ramana'), ('Sudeep'), ('Lakshman'), ('Harmeet');

-- Junction table and it is used in many to many mapping
CREATE TABLE project_contact
(
	project_id INT NOT NULL,
	contact_id INT NOT NULL,
	FOREIGN KEY(project_id) REFERENCES project_info(proj_id),
	FOREIGN KEY(contact_id) REFERENCES contacts_t(contact_id),
	PRIMARY KEY(project_id, contact_id)
);

-- This is not in 1 NF, Because multiple column contains the same type of data
CREATE TABLE proj_dup
(
	proj_id SERIAL NOT NULL PRIMARY KEY,
	proj_name VARCHAR(100) NOT NULL,
	contact_1 VARCHAR(100) NOT NULL,
	contact_2 VARCHAR(100) NOT NULL,
	contact_3 VARCHAR(100) NOT NULL,
);


-- I want to get the list of all the projects where Ravi  and Pooja are one of my contacts
SELECT *
FROM 
proj_dup
WHERE
contact_1 IN  ('Ravi', 'Pooja')
OR
contact_2 IN  ('Ravi', 'Pooja')
or
contact_3 IN  ('Ravi', 'Pooja')
;


-- 2nd Normal
-- 90% you will fetch data out of the system

-- 2nd Normal form
-- already be in first normal form
-- partitial dependency on the primary keu
SELECT * FROM project_contact;

SELECT * FROM contacts_t;
SELECT * FROM project_info;

insert into project_contact
VALUES
(1, 3); -- sap hana and sudeep is the contact




ALTER TABLE project_contact
ADD COLUMN contact_phone CHAR(10) ;


ALTER TABLE project_contact
ADD COLUMN contact_phone CHAR(10) ;


UPDATE project_contact
SET contact_phone  = '9988776655';


-- 2ND Normal form can only be applied to tables that have composite primary key
-- Candidate keys = project_id and contact_id
-- contact_phone - non primary column
SELECT * FROM project_contact;


ALTER TABLE project_contact
ADD COLUMN security_code CHAR(3) ;


UPDATE project_contact
SET security_code  = 'ABC';

INSERT INTO project_contact
values
(1, 2, '8848484844', 'ZXY');


INSERT INTO project_contact
values
(2, 2, '8848484844', 'YIL');

update project_contact
SET contact_id = 1
SET contact_phone = '5678956789'
WHERE
project_id = 1
AND
contact_id = 3;

select * FROM project_contact;


ALTER  TABLE contacts_t
ADD COLUMN contact_phone CHAR(10);

ALTER TABLE project_contact
DROP COLUMN contact_phone;



select * FROM project_contact;

-- 3rd Normal



SELECT * FROM contacts_t;
-- if I know the contact_id I can get the contact_name
-- contact_id -> contact_name
-- contact_id -> contact_phone


INSERT INTO contacts_t
(contact_name, contact_phone)
VALUES
('Aditi', '833838309'),
('Aditi', '839303030'),
('Ramana', '8855443344');



-- contact_id --> contact_phone
SELECT * FROM contacts_t
ORDER BY contact_name;



ALTER TABLE contacts_t
ADD COLUMN  contact_loc VARCHAR(100) NOT NULL DEFAULT  'Kolkata';


UPDATE contacts_t
SET contact_loc = 'Jamshedpur'
WHERE contact_id % 2 = 0;

-- contact_id -> contact_loc TRUE
-- contact_name -> contact_loc FALSE
-- contact_loc -> contact_name FALSE
-- 3RD NORMAL FORM there should not be dependency between non primary keys
-- that means if you know one non primary key you can uniquely identy another non primary key
SELECT * FROM contacts_t ;




ALTER TABLE contacts_t
ADD COLUMN  contact_state VARCHAR(100) NOT NULL DEFAULT  'West Bengal';

UPDATE contacts_t
SET contact_state = 'Jharkhand'
WHERE
contact_loc = 'Jamshedpur';


-- contact_loc -- > contact_state Violating the third normal form
SELECT * FROM contacts_t ;

-- There are more than one null values
-- so I will remove the NULL values so that I can make the contact_phone AS UNIQUE
DELETE FROM contacts_t WHERE contact_phone IS NULL;

-- Can you remove all the rows where contact_phone is null and just leave one row 
-- wirh contact_phone as NULL;


SELECT * FROM contacts_t;

ALTER TABLE contacts_t
ADD CONSTRAINT phone_uniq UNIQUE(contact_phone);


--- contact phone is also part of the candidate keys

ALTER TABLE contacts_t
DROP COLUMN contact_state;


SELECT * FROM contacts_t

-- 3rd Boyce Codd Law (10 min)
-- Trigger
-- Cursors