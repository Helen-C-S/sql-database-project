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
    CONSTRAINT at_least_one_contact_method CHECK ( (email IS NOT NULL) OR (phone_no IS NOT NULL) )
);


/*-- test valid entries
INSERT INTO member (first_name, last_name, dob, email, phone_no, enrollment_date) VALUES
(' Anna ',   'Jensen',    '2006-02-01', 'anna_jensen@ek.dk', '+4512345678', '2017-07-01'),
('Lars',     'Nielsen ',  '2006-02-01', NULL, '+4512345678', '2017-07-02'),
('Theo',     'Winther',   '2026-02-12', 'theo_winther@ek.dk', NULL, '2017-07-03')
;

SELECT *
FROM member;*/

/*-- test entry that violates the contact info constraint
INSERT INTO member (first_name, last_name, dob, email, phone_no, enrollment_date) VALUES
('Mette',    'Hansen', '2006-02-02', NULL, NULL, '2017-07-04')
;*/



-- create book table
CREATE TABLE book (
	book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(120) NOT NULL,
    publication_year SMALLINT, 
    isbn VARCHAR(30) DEFAULT NULL,
    CONSTRAINT is_valid_year CHECK ((publication_year < 2100) AND (publication_year > 1450))
);


/*-- test valid entries for book table
INSERT INTO book (title, publication_year, isbn) VALUES
(' Anna Karenina',  1875, '9780140449174'),
('War and Peace', 1869, NULL),
('East of Eden', 1953,   '9780140449174')
;

SELECT * 
FROM book;*/

/*-- test an invalid entry for book table
INSERT INTO book (title, publication_year, isbn) VALUES
('Ninety-five theses',  1360, NULL)
;*/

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

