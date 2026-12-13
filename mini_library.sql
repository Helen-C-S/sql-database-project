/* =========================================================
   ## READ-ME
   
   mini-library: exam assignment, Databaser (EK)
   Author:  Helen Connor Sørensen
   Date:    14.12.2026 (hand-in date)
   DBMS:    MariaDB (run in DBeaver)
   Connection: localhost, port 3306

   Contents:
     0) Clean start: drop and create the database
     1) Tables and constraints
     2) Test data
     3) Queries for Part C, questions 1-9
     4) Reflection (Part D)

   How to run:
     Run the whole script from top to bottom (Alt+X in DBeaver).
     It drops and recreates the database, mini_library, so it can be re-run.
     Results depend on the date ie calculation of whether a book is overdue or not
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
-- no stable natural key, so surrogate key generated using AUTO_INCREMENT
-- constraints: at least one contact method (email or phone) and valid date-of-birth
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
-- no stable natural key, so surrogate key generated using AUTO_INCREMENT
-- isbn is optional but unique because not all books have an isbn
-- constraints valid publication year and isbn unique
CREATE TABLE book (
	book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(120) NOT NULL,
    publication_year SMALLINT, 
    isbn VARCHAR(30) DEFAULT NULL,
    is_in_circulation BOOL NOT NULL DEFAULT 1,
    CONSTRAINT chk_valid_year CHECK ((publication_year < 2100) AND (publication_year > 1450)),
    CONSTRAINT uq_isbn UNIQUE (isbn)
);



-- create author table
-- no stable natural key, so surrogate key generated using AUTO_INCREMENT
-- whole name for author because not all authors have first and last names eg Plato
-- sort name for the order that the books appear on the shelves
CREATE TABLE author (
	author_id INT PRIMARY KEY AUTO_INCREMENT,
    author_name VARCHAR(120) NOT NULL,
    sort_name VARCHAR(120) NOT NULL  
);



-- create loan table, which has member_id and book_id as foreign keys
-- Surrogate key generated using AUTO_INCREMENT because the same member can loan the same book more than once
-- Foreign Keys are book_id and member_id from the book and member tables respectively
-- constraints: date checks: due date after loan date and return date after loan date
DROP TABLE IF EXISTS loan;
CREATE TABLE loan (
  loan_id 		INT PRIMARY KEY AUTO_INCREMENT,
  member_id		INT NOT NULL,
  book_id		INT NOT NULL,
  loan_date		DATE NOT NULL DEFAULT CURDATE(),
  due_date		DATE NOT NULL DEFAULT (DATE_ADD(loan_date, INTERVAL 14 DAY)),
  return_date	DATE DEFAULT NULL,
  CONSTRAINT fk_loan_member FOREIGN KEY (member_id) REFERENCES member(member_id),
  CONSTRAINT fk_loan_book  FOREIGN KEY (book_id)  REFERENCES book(book_id),
  CONSTRAINT chk_return_after_loan CHECK (return_date IS NULL OR return_date >= loan_date),
  CONSTRAINT chk_due_after_loan CHECK (due_date > loan_date)
);



-- create authorship table
-- book_id and author_id combine to generate unique composite primary key
-- constraints: the author_order has to be positive
-- contraints: the author_order and book_id are also unique because a book cannot have more than one first author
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



/*
================================================================================
2) Test data
================================================================================
*/

-- test data member, 20 items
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


-- test data for book, 17 items
INSERT INTO book (title, publication_year, isbn, is_in_circulation) VALUES
('Pride and Prejudice', 1813, '978-0-000000-01-1', 1),
('Sense and Sensibility', 1811, '978-0-000000-02-2', 1),
('Emma', 1815, NULL, 1),
('Good Omens', 1990, '978-0-000000-03-3', 1),
('Mort', 1987, '978-0-000000-04-4', 1),
('Coraline', 2002, '978-0-000000-05-5', 1),
('Out of Africa', 1937, '978-0-000000-06-6', 1),
('Anecdotes of Destiny', 1958, NULL, 1),
('Freakonomics', 2005, '978-0-000000-07-7', 1),
('The Elements of Style', 1959, '978-0-000000-08-8', 0),
('Beowulf', NULL, NULL, 1),
('Barndom', 1967, '978-0-000000-09-9', 1),
('Ungdom', 1967, '978-0-000000-10-0', 1),
('Gift', 1971, '978-0-000000-11-1', 1),
('Nineteen Eighty-Four', 1949, '978-0-000000-12-2', 1),
('Animal Farm', 1945, '978-0-000000-13-3', 0),
('Database System Concepts', 1986, '978-0-000000-14-4', 1)
;

SELECT *
FROM book;



-- test valid entries for author table, 14 items
INSERT INTO author (author_name, sort_name) VALUES
('Jane Austen', 'Austen, Jane'),
('Terry Pratchett', 'Pratchett, Terry'),
('Neil Gaiman', 'Gaiman, Neil'),
('Karen Blixen', 'Blixen, Karen'),
('Steven D. Levitt', 'Levitt, Steven D.'),
('Stephen J. Dubner', 'Dubner, Stephen J.'),
('William Strunk Jr.', 'Strunk, William, Jr.'),
('E. B. White', 'White, E. B.'),
('Tove Ditlevsen', 'Ditlevsen, Tove'),
('George Orwell', 'Orwell, George'),
('Abraham Silberschatz', 'Silberschatz, Abraham'),
('Henry F. Korth', 'Korth, Henry F.'),
('S. Sudarshan', 'Sudarshan, S.'),
('Plato', 'Plato')
;


SELECT * 
FROM author;



-- test valid entries for authorship table, 21 items
INSERT INTO authorship (book_id, author_id, author_order) VALUES
(1,1,1),
(2,1,1),
(3,1,1),
(4,2,1),
(4,3,2),
(5,2,1),
(6,3,1),
(7,4,1),
(8,4,1),
(9,5,1),
(9,6,2),
(10,7,1),
(10,8,2),
(12,9,1),
(13,9,1),
(14,9,1),
(15,10,1),
(16,10,1),
(17,11,1),
(17,12,2),
(17,13,3)
;

SELECT *
FROM authorship;


-- test data for loan table, 30 items
INSERT INTO loan (member_id, book_id, loan_date, due_date, return_date) VALUES 
(16, 10, '2017-01-09', '2017-01-23', '2017-01-20'),
(4, 1, '2018-03-05', '2018-03-19', '2018-03-17'),
(16, 4, '2019-05-06', '2019-05-20', '2019-05-19'),
(4, 16, '2019-09-02', '2019-09-16', '2019-09-13'),
(11, 12, '2021-06-07', '2021-06-21', '2021-06-20'),
(9, 12, '2022-08-01', '2022-08-15', '2022-08-10'),
(19, 15, '2023-02-06', '2023-02-20', '2023-02-17'),
(3, 4, '2024-03-04', '2024-03-18', '2024-03-15'),
(19, 7, '2024-05-06', '2024-05-20', '2024-05-18'),
(10, 9, '2024-10-07', '2024-10-21', '2024-10-21'),
(9, 1, '2025-01-06', '2025-01-20', '2025-01-18'),
(12, 13, '2025-02-03', '2025-02-17', '2025-02-14'),
(17, 15, '2025-04-07', '2025-04-21', '2025-04-30'),
(1, 1, '2025-06-02', '2025-06-16', '2025-06-14'),
(5, 9, '2025-06-02', '2025-06-16', '2025-06-13'),
(14, 6, '2025-07-07', '2025-07-21', '2025-07-19'),
(7, 4, '2025-09-01', '2025-09-15', '2025-09-12'),
(3, 8, '2025-11-03', '2025-11-17', '2025-11-14'),
(10, 1, '2026-02-02', '2026-02-16', '2026-02-20'),
(17, 14, '2026-03-02', '2026-03-16', '2026-03-10'),
(1, 2, '2026-09-07', '2026-09-21', '2026-09-19'),
(2, 1, '2026-10-05', '2026-10-19', NULL),
(13, 4, '2026-10-12', '2026-10-26', NULL),
(10, 17, '2026-10-19', '2026-11-02', '2026-11-01'),
(2, 15, '2026-11-02', '2026-11-16', NULL),
(13, 9, '2026-11-09', '2026-11-23', NULL),
(19, 3, '2026-11-16', '2026-11-30', NULL),
(20, 6, '2026-11-25', '2026-12-09', NULL),
(1, 12, '2026-12-01', '2026-12-15', NULL),
(3, 5, '2026-12-03', '2026-12-17', NULL)
;


SELECT *
FROM loan;




/*
 ===============================================================================
3) Queries for part C (questions 1-9)
 ===============================================================================
 */

USE mini_library;

-- 1) Current loans with clear indications
-- Make a list of books that haven't been returned with:
-- member's full name
-- book title
-- loan date and due date
-- an extra column with a "overdue" flag, either bool or Y/N

SELECT l.member_id,	
	CONCAT_WS(' ', 
		-- first name proper
		CONCAT(
    		UPPER(LEFT(TRIM(m.first_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.first_name), 2))
  		),
  		-- middle name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.middle_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.middle_name), 2))
  		),
  		-- last name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.last_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.last_name), 2))
  		)
	) AS full_name_proper,
	b.title,
	l.loan_id,
	l.loan_date AS loaned_on,
	l.due_date AS due,
	CASE
    	WHEN (l.due_date < CURDATE()) THEN 1
    	ELSE 0
  	END AS is_overdue
FROM loan AS l
JOIN member AS m ON l.member_id = m.member_id
JOIN book   AS b ON l.book_id   = b.book_id
WHERE l.return_date IS NULL
ORDER BY l.due_date;

/*
### 2) Overblik over medlemmer med for mange forsinkelser
Find medlemmer der har **mindst 2** udlån som er **for sent** (og endnu ikke afleveret).
Returnér medlem og antal for sene udlån.

Find library members who have at least two loans that are late and not returned yet. 
Return the member and the number of overdue loans.
*/

SELECT 
	l.member_id,
	CONCAT_WS(' ', 
		-- first name proper
		CONCAT(
    		UPPER(LEFT(TRIM(m.first_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.first_name), 2))
  		),
  		-- middle name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.middle_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.middle_name), 2))
  		),
  		-- last name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.last_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.last_name), 2))
  		)
	) AS full_name_proper,
	COUNT(*) AS count_overdue
FROM loan AS l
JOIN member AS m ON l.member_id = m.member_id
WHERE ((return_date IS NULL) AND (due_date < CURDATE()))
GROUP BY l.member_id
HAVING COUNT(*) >= 2
ORDER by count_overdue DESC, l.member_id ASC;

/*
### 3) “Hvem bruger aldrig biblioteket?”
Find medlemmer der **aldrig har lånt en bog**.
Returnér medlem og oprettelsesdato (så personalet kan kontakte dem).

Find members who have never borrowed a book. Find the member and the enrollment date, 
so the staff can contact them.
*/

SELECT 
	m.member_id,
	CONCAT_WS(' ', 
		-- first name proper
		CONCAT(
    		UPPER(LEFT(TRIM(m.first_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.first_name), 2))
  		),
  		-- middle name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.middle_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.middle_name), 2))
  		),
  		-- last name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.last_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.last_name), 2))
  		)
	) AS full_name_proper,
	m.enrollment_date,
	-- show is_active flag to show if someone is still living in the neighbourhood
	m.is_active 
FROM member AS m
LEFT JOIN loan AS l ON m.member_id = l.member_id
WHERE l.due_date IS NULL
ORDER BY m.member_id;


/*
### 4) Mest populære bøger
Vis en top-liste over de **5 mest udlånte bøger** (i hele datasættet), med:
- bogtitel
- antal udlån

Make a list of the top 5 most borrowed books. Return:
- the title
- number of loans
*/

SELECT 
	l.book_id,
	b.title AS title,
	COUNT(l.due_date) AS count_loans
FROM loan AS l
JOIN book AS b ON l.book_id = b.book_id
GROUP BY l.book_id
ORDER BY count_loans DESC
LIMIT 5;


/*
### 5) Forfatter-overblik
Lav en liste over forfattere med:
- forfatter-navn
- antal **forskellige** bøger de har i kataloget
Vis kun forfattere med mere end 1 bog.

Make a list of authors. Show the author name, the number of books in the catalog.
Limit to authors with more than 1 book.
*/

SELECT aus.author_id,
	a.author_name,
	SUM(CASE 
		WHEN aus.author_order = 1 THEN 1 
		ELSE 0 
		END) 
		AS count_books_first_author,
	COUNT(aus.book_id) AS count_books_authored
FROM authorship AS aus
JOIN author AS a ON aus.author_id = a.author_id
GROUP BY aus.author_id
HAVING count_books_authored >= 2
ORDER BY count_books_authored DESC, count_books_first_author DESC;

/*
### 6) “Statusliste” for bøger (til personalet)
Lav en liste over alle bøger i kataloget, med en kolonne der viser en tydelig status:
- “Udlånt” hvis bogen lige nu er på aktivt udlån
- ellers “Ledig”

-- Make a status list for all books for the staff.
For each book, create a column that shows either borrowed or available.
*/

SELECT b.book_id,
	b.title,
	l.member_id AS member_id_current_borrower,
	l.due_date,
	CASE
		-- withdrawn means the book is no longer available eg in bad repair, stolen
		WHEN (b.is_in_circulation = 0) THEN 'withdrawn'
		-- available means it's on the shelves because the join did not return a loan_id
		WHEN (l.loan_id IS NULL) THEN 'available'
		-- borrowed but have not exceeded the due date yet
		WHEN (l.due_date >= CURDATE()) THEN 'borrowed'
		-- overdue because due date exceeded
		WHEN (l.due_date < CURDATE()) THEN 'overdue'
		ELSE 'unknown'
	END AS status
FROM book AS b
LEFT JOIN loan AS l 
	ON l.book_id = b.book_id
	AND l.return_date IS NULL -- will only return a loan_id when the book is not returned
ORDER BY status DESC;

/*
### 7) Historik for ét medlem
Lav en forespørgsel der kan bruges til at slå **ét medlem op** (fx via email eller medlemsnummer) og vise:
- alle deres udlån (og om de er afleveret/ikke afleveret)
- en samlet total (fx antal udlån eller antal aktive udlån)

History for each member.
Make a query, that can be used to look up a member (one at a time) via email or member_id and show:
- all the books they have borrowed (and whether they have been returned or not)
- a total amount showing either number of loans or the number of current loans
*/

SELECT totals.member_id, 
	CONCAT_WS(' ', 
		-- first name proper
		CONCAT(
    		UPPER(LEFT(TRIM(m.first_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.first_name), 2))
  		),
  		-- middle name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.middle_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.middle_name), 2))
  		),
  		-- last name proper
  		CONCAT(
    		UPPER(LEFT(TRIM(m.last_name), 1)),
    		LOWER(SUBSTRING(TRIM(m.last_name), 2))
  		)
	) AS full_name_proper,
	m.email,
	m.is_active AS currently_active,
	b.title,
	l.loan_date,
	l.due_date,
	CASE
		WHEN l.return_date IS NULL THEN 'Not returned'
		ELSE 'Returned'
	END AS Returned_book,
	totals.current_loans AS total_current_loans, 	
	totals.total_loans AS total_all_loans
FROM (
	-- calculate totals in subquery
	SELECT l.member_id, 
		SUM(CASE 
			WHEN l.return_date IS NULL THEN 1 
			ELSE 0 
			END) AS current_loans,
		COUNT(l.loan_date) AS total_loans
	FROM loan AS l
	GROUP BY l.member_id
	) AS totals
JOIN member AS m ON totals.member_id = m.member_id
JOIN loan AS l ON l.member_id = m.member_id 
JOIN book AS b ON b.book_id = l.book_id
-- query one at a time
-- WHERE m.member_id = 19
WHERE m.email = 'eva.bertelsen@example.com'
ORDER BY member_id DESC, due_date DESC
;

/*
### 8) Datakvalitet: oprydning i tekstfelter
Biblioteket opdager at nogle emails/navne har blandet store/små bogstaver og ekstra mellemrum.
Lav én eller flere SQL-kommandoer der retter dette i dine testdata (fx trim og ensret casing), så output bliver mere ensartet.
*/

-- check that the expression to change the first_name works
SELECT first_name,
	-- first name proper
		CONCAT(
    		UPPER(LEFT(TRIM(first_name), 1)),
    		LOWER(SUBSTRING(TRIM(first_name), 2))
  		) AS first_name_proper
FROM member;

-- update first names
UPDATE member
-- no WHERE intentionally
SET first_name = CONCAT(
    		UPPER(LEFT(TRIM(first_name), 1)),
    		LOWER(SUBSTRING(TRIM(first_name), 2))
			);

SELECT first_name
FROM member;


-- check that the expression to change the middle_name works
SELECT middle_name,
	-- middle name proper
		CONCAT(
    		UPPER(LEFT(TRIM(middle_name), 1)),
    		LOWER(SUBSTRING(TRIM(middle_name), 2))
  		) AS middle_name_proper
FROM member;

-- update middle names
UPDATE member
-- no WHERE intentionally
SET middle_name = CONCAT(
    		UPPER(LEFT(TRIM(middle_name), 1)),
    		LOWER(SUBSTRING(TRIM(middle_name), 2))
			);

SELECT middle_name
FROM member;

-- check that the expression to change the last_name works
SELECT last_name,
	-- middle name proper
		CONCAT(
    		UPPER(LEFT(TRIM(last_name), 1)),
    		LOWER(SUBSTRING(TRIM(last_name), 2))
  		) AS last_name_proper
FROM member;

-- update last names
UPDATE member
-- no WHERE intentionally
SET last_name = CONCAT(
    		UPPER(LEFT(TRIM(last_name), 1)),
    		LOWER(SUBSTRING(TRIM(last_name), 2))
			);

SELECT last_name
FROM member;


-- check that tidying expression works for email
SELECT email,
	LOWER(TRIM(email)) AS email_proper
FROM member;

UPDATE member
SET email = LOWER(TRIM(email));

SELECT email
FROM member;

-- make a final query showing the updated columns
SELECT first_name,
	middle_name,
	last_name,
	email
FROM member;

/*
 * ### 9) Ekstra (valgfri, men giver bonus ved vurdering)
Skriv en kort sektion i din `.sql` fil (kommenteret), hvor du:
- viser hvordan man sikkert kan rette en fejlindtastning i et udlån 
(fx forkert retur-dato) på en måde hvor man kan fortryde ændringen, 
hvis man opdager fejl.

Optional extra question, that can give a bonus.
Write a short commented section showing:
- how you can safely correct a wrong entry for a loan (eg wrong return-date)
in a way that you can rollback the change, if there is an input error
 */

/*
-- transaction
START TRANSACTION;

-- preview
SELECT *
FROM loan
WHERE loan_id = 21;

-- return book via loan table using UPDATE
UPDATE loan
SET return_date = '2026-09-20'
WHERE loan_id = 21;

-- check
SELECT *
FROM loan
WHERE loan_id = 21;

-- if transaction regretted
ROLLBACK; -- or COMMIT to go ahead

-- check rollback
SELECT *
FROM loan
WHERE loan_id = 21;



*/




/*
 ===============================================================================
4) Reflections for part D
 ===============================================================================
 */

/*
/*
The design has three core entities (member, book, author) and two associative entities (loan, authorship)
resolving the many-to-many relationships. Member, book and author have surrogate keys (AUTO_INCREMENT)
because there is no stable natural key. Authorship is a pure junction with a composite key
(book_id, author_id), plus UNIQUE (book_id, author_order). Loan has a surrogate key (loan_id) because the
same member can borrow the same book more than once. UNIQUE on isbn prevents duplicate books. Author has
author_name (whole, since not all names split into first and last) and sort_name for correct sorting.
Spelling variants could go in a table of alternative names. The obvious extension is Work, Edition and Copy
(1:0..* between them), with Author generalised to Person, contribution tables to Work and Edition, loans
linked to Copy, and lookup tables for publisher, role and media type.
*/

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

/*-- expected fail: test an NULL entry for author table
INSERT INTO author (author_name, sort_name) VALUES
('Martin Luther',  NULL)
;*/

