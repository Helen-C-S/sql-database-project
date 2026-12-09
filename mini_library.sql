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

DROP DATABASE IF EXISTS mini_library;
CREATE DATABASE mini_library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mini_library;

DROP TABLE IF EXISTS member;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS author;
DROP TABLE IF EXISTS authorship;
DROP TABLE IF EXISTS loan;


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
    CONSTRAINT at_least_one_contact_method CHECK ( (email IS NOT NULL) OR (phone_no IS NOT NULL) ),
    CONSTRAINT chk_valid_dob CHECK ((dob < enrollment_date) AND (dob > '1890-01-01'))
);




-- create book table
CREATE TABLE book (
	book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(120) NOT NULL,
    publication_year SMALLINT, 
    isbn VARCHAR(30) DEFAULT NULL,
    is_in_circulation BOOL NOT NULL DEFAULT 1,
    CONSTRAINT chk_valid_year CHECK ((publication_year < 2100) AND (publication_year > 1450)),
    CONSTRAINT uq_isbn UNIQUE isbn
);




-- create author table
CREATE TABLE author (
	author_id INT PRIMARY KEY AUTO_INCREMENT,
    author_name VARCHAR(120) NOT NULL,
    sort_name VARCHAR(120) NOT NULL  
);


-- test valid entries for author table
INSERT INTO author (author_name, sort_name) VALUES
('Jane Austen', 'Austen, Jane'),
('Plato', 'Plato'),
('John Steinbeck',   'Steinbeck, John')
;

SELECT * 
FROM author;

/*-- test an invalid entry for author table
INSERT INTO author (author_name, sort_name) VALUES
('Martin Luther',  NULL)
;*/

-- create loan table, which has member_id and book_id as foreign keys
DROP TABLE IF EXISTS loan;
CREATE TABLE loan (
  loan_id 		INT PRIMARY KEY AUTO_INCREMENT,
  member_id		INT NOT NULL,
  book_id		INT NOT NULL,
  loan_date		DATE NOT NULL,
  due_date		DATE NOT NULL DEFAULT (DATE_ADD(loan_date, INTERVAL 14 DAY)),
  return_date	DATE DEFAULT NULL,
  CONSTRAINT fk_loan_member FOREIGN KEY (member_id) REFERENCES member(member_id),
  CONSTRAINT fk_loan_book  FOREIGN KEY (book_id)  REFERENCES book(book_id),
  CONSTRAINT chk_return_after_loan CHECK (return_date IS NULL OR return_date >= loan_date),
  CONSTRAINT chk_due_after_loan CHECK (due_date > loan_date)
);

/*-- test valid entries for loan table
INSERT INTO loan (member_id, book_id, loan_date, return_date) VALUES
(1, 1, CURDATE(), NULL);

SELECT *
FROM loan;*/

/*-- test invalid entries
INSERT INTO loan (member_id, book_id, loan_date, due_date, return_date) VALUES
(1, 1, CURDATE(), DATE_ADD(loan_date, INTERVAL 14 DAY), NULL)
;*/



-- create authorship table, which has member_id and book_id as foreign keys
DROP TABLE IF EXISTS authorship;
CREATE TABLE authorship (
  book_id		INT NOT NULL,
  author_id		INT NOT NULL,
  author_order	INT NOT NULL DEFAULT 1,
  PRIMARY KEY (book_id, author_id),
  CONSTRAINT fk_authorship_author FOREIGN KEY (author_id) REFERENCES author(author_id),
  CONSTRAINT fk_authorship_book  FOREIGN KEY (book_id)  REFERENCES book(book_id),
  CONSTRAINT chk_author_order_positive CHECK (author_order >= 1),
  CONSTRAINT uq_book_author_order UNIQUE (book_id, author_order)
);


/*-- test valid entries for authorship table
INSERT INTO authorship (book_id, author_id) VALUES
(1, 1);

SELECT *
FROM authorship;*/


/*
================================================================================
2) Test data
================================================================================
*/

-- test data member
INSERT INTO member (first_name, middle_name, last_name, dob, email, phone_no, enrollment_date, is_active) VALUES
('Anna', 'Marie', 'Jensen', '1985-03-14', 'anna.jensen@example.com', '+4521345678', '2019-02-11', 1),
('  lars ', NULL, 'NIELSEN', '1972-11-02', 'Lars.Nielsen@Example.COM ', '+4522456789', '2018-06-20', 1),
('Mette', NULL, 'Hansen', '1990-07-28', 'mette.hansen@example.org', NULL, '2020-01-15', 1),
('Jonas', 'Peter', 'Pedersen', '1968-04-09', NULL, '+4523567890', '2017-09-03', 0),
('Sofie', NULL, 'andersen ', '2012-05-17', ' SOFIE.ANDERSEN@example.net', '+4524678901', '2021-08-30', 1),
('Emil', NULL, 'Christensen', '2015-10-21', NULL, '+4525789012', '2022-03-12', 1),
('Freja', 'Louise', 'Larsen', '1995-12-01', 'freja.larsen@example.com', NULL, '2023-05-07',1),
('Noah', NULL, 'Sørensen', '2017-02-14', 'noah.sorensen@example.org', '+4526890123', '2023-09-01', 1),
('Ida', NULL, 'Rasmussen', '1958-08-30', 'IDA.Rasmussen@EXAMPLE.org', NULL, '2016-04-22', 1),
('William', 'Emil', 'Jørgensen', '2001-06-11', 'william.j@example.net', '+4527901234', '2019-11-05', 1),
('Clara', NULL, 'Madsen', '1979-01-25', NULL, '+4528012345', '2021-02-18',0),
('Oliver', NULL, 'Kristensen', '2009-09-09', 'oliver.kristensen@example.com', '+4529123456', '2024-01-10', 1),
(' alma', 'Kathrine', 'OLSEN  ', '1988-03-03', 'alma.olsen@example.com', '+4530234567', '2022-10-14', 1),
('Malthe', NULL, 'Thomsen', '2016-07-19', NULL, '+4531345678', '2024-06-03', 1),
('Ella', NULL, 'Poulsen', '1993-10-05', 'ella.poulsen@example.org', NULL, '2025-03-27', 1),
('Victor', NULL, 'Knudsen', '1964-02-27', 'victor.knudsen@example.net', '+4532456789', '2015-08-19', 0),
('Laura ', 'Sofie', ' schmidt', '2004-11-23', ' Laura.Schmidt@example.COM', NULL, '2023-01-09', 1),
('Magnus', NULL, 'Mortensen', '1999-04-16', NULL, '+4533567890', '2025-09-15', 1),
('Eva', 'Birgitte', 'Bertelsen', '1951-09-12', 'eva.bertelsen@example.com', '+4534678901', '2018-02-01', 1),
('Åse', NULL, 'Ærø', '2018-12-04', NULL, '+4535789012', '2025-11-20', 1)
;

 
SELECT *
FROM member;


-- test data for book

INSERT INTO book (title, publication_year, isbn) VALUES
(' Anna Karenina',  1875, '9780140449174'),
('War and Peace', 1869, NULL),
('East of Eden', 1953,   '9780140449174')
;

SELECT * 
FROM book;*/



title,publication_year,isbn,is_in_circulation
Pride and Prejudice,1813,978-0-000000-01-1,1
Sense and Sensibility,1811,978-0-000000-02-2,1
Emma,1815,NULL,1
Good Omens,1990,978-0-000000-03-3,1
Mort,1987,978-0-000000-04-4,1
Coraline,2002,978-0-000000-05-5,1
Out of Africa,1937,978-0-000000-06-6,1
Anecdotes of Destiny,1958,NULL,1
Freakonomics,2005,978-0-000000-07-7,1
The Elements of Style,1959,978-0-000000-08-8,0
Beowulf,NULL,NULL,1
Barndom,1967,978-0-000000-09-9,1
Ungdom,1967,978-0-000000-10-0,1
Gift,1971,978-0-000000-11-1,1
Nineteen Eighty-Four,1949,978-0-000000-12-2,1
Animal Farm,1945,978-0-000000-13-3,0
Database System Concepts,1986,978-0-000000-14-4,1



/*
================================================================================
Constraint tests
================================================================================
*/

/*-- expected fail: entry violates the contact info constraint
INSERT INTO member (first_name, last_name, dob, email, phone_no, enrollment_date) VALUES
('Mette',    'Hansen', '2006-02-02', NULL, NULL, '2017-07-04')
;*/

/*-- expected fail: publication year invalid
INSERT INTO book (title, publication_year, isbn) VALUES
('Ninety-five theses',  1360, NULL)
;*/

