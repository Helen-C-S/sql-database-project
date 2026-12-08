/* =========================================================
   MiniBibliotek: exam assignment, Databaser (EK)
   Author:  Helen Connor Sørensen
   Date:    14.12.2026 (hand-in date)
   DBMS:    MariaDB (run in DBeaver)

   Contents:
     0) Clean start: drop and create the database
     1) Tables and constraints
     2) Test data
     3) Queries for Part C, questions 1-9
     4) Reflection (Part D)

   How to run:
     Run the whole script from top to bottom (Alt+X in DBeaver).
     It drops and recreates the database, so it can be re-run.
   ========================================================= */

/*==========================================================
0) Drop and create the database
  ========================================================== */

SET NAMES utf8mb4;
DROP DATABASE IF EXISTS mini_library;
CREATE DATABASE mini_library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mini_library;

DROP TABLE IF EXISTS member;
DROP TABLE IF EXISTS loan;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS authorship;
DROP TABLE IF EXISTS author;

/*==========================================================
1) Table and constraints
  ========================================================== */

-- create member table
CREATE TABLE member (
	member_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50) DEFAULT NULL,
    last_name VARCHAR(50) NOT NULL,
    dob DATE NOT NULL,
    email VARCHAR(120) DEFAULT NULL,
    phone_no VARCHAR(20) DEFAULT NULL,
    enrollment_date DATE NOT NULL DEFAULT CURDATE(),
    is_active BOOL NOT NULL DEFAULT 1,
    CONSTRAINT at_least_one_contact_method CHECK ( (email IS NOT NULL) OR (phone_no IS NOT NULL) )
);

SELECT *
FROM member;

-- test valid entries
INSERT INTO member (first_name, last_name, dob, email, phone_no, enrollment_date) VALUES
(' Anna ',   'Jensen',    '2006-02-01', 'anna_jensen@ek.dk', '+4512345678', '2017-07-01'),
('Lars',     'Nielsen ',  '2006-02-01', NULL, '+4512345678', '2017-07-02'),
('Theo',     'Winther',   '2026-02-12', 'theo_winther@ek.dk', NULL, '2017-07-03')
;

SELECT *
FROM member;

-- test entry that violates the contact info constraint
INSERT INTO member (first_name, last_name, dob, email, phone_no, enrollment_date) VALUES
('Mette',    'Hansen', '2006-02-02', NULL, NULL, '2017-07-04')
;


