-- ------------------------------------------------------------
-- Library Management System Database
-- Author: Your Name
-- Description: SQL project with tables, relationships, views,
--              stored procedures, triggers, and sample queries.
-- ------------------------------------------------------------

-- Create database
CREATE DATABASE IF NOT EXISTS LibraryDB;
USE LibraryDB;

-- --------------------
-- 1. TABLES
-- --------------------

-- Students Table
CREATE TABLE Students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    department VARCHAR(50),
    join_date DATE
);

-- Books Table
CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100),
    genre VARCHAR(50),
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1
);

-- Issued Books Table
CREATE TABLE IssuedBooks (
    issue_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    book_id INT,
    issue_date DATE,
    return_date DATE,
    status VARCHAR(20) DEFAULT 'Issued',

    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

-- --------------------
-- 2. SAMPLE DATA
-- --------------------

INSERT INTO Students (name, email, department, join_date) VALUES
('Akshit Bahuguna', 'akshit@example.com', 'CSE', '2023-07-01'),
('Anjali Panwar', 'anjali@example.com', 'IT', '2023-06-20'),
('Rahul Kumar', 'rahul@example.com', 'ECE', '2022-08-12');

INSERT INTO Books (title, author, genre, total_copies, available_copies) VALUES
('Operating Systems', 'Galvin', 'Education', 5, 5),
('Clean Code', 'Robert Martin', 'Programming', 3, 3),
('The Alchemist', 'Paulo Coelho', 'Fiction', 4, 4);

INSERT INTO IssuedBooks (student_id, book_id, issue_date, return_date) VALUES
(1, 2, '2024-01-10', NULL),
(2, 1, '2024-01-12', NULL);

-- Update available copies
UPDATE Books SET available_copies = available_copies - 1 WHERE book_id = 2;
UPDATE Books SET available_copies = available_copies - 1 WHERE book_id = 1;

-- --------------------
-- 3. VIEW
-- --------------------
CREATE VIEW View_IssuedBooks AS
SELECT s.name AS student, b.title AS book, i.issue_date, i.return_date, i.status
FROM IssuedBooks i
JOIN Students s ON i.student_id = s.student_id
JOIN Books b ON i.book_id = b.book_id;

-- --------------------
-- 4. STORED PROCEDURE
-- Issue a book to a student
-- --------------------
DELIMITER $$
CREATE PROCEDURE IssueBook(IN s_id INT, IN b_id INT)
BEGIN
    UPDATE Books 
    SET available_copies = available_copies - 1
    WHERE book_id = b_id AND available_copies > 0;

    INSERT INTO IssuedBooks(student_id, book_id, issue_date)
    VALUES (s_id, b_id, CURDATE());
END$$
DELIMITER ;

-- --------------------
-- 5. TRIGGER
-- Prevent issuing book when stock = 0
-- --------------------
DELIMITER $$
CREATE TRIGGER prevent_issue_if_empty
BEFORE INSERT ON IssuedBooks
FOR EACH ROW
BEGIN
    DECLARE copies INT;
    SELECT available_copies INTO copies FROM Books WHERE book_id = NEW.book_id;
    IF copies = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No copies available to issue!';
    END IF;
END$$
DELIMITER ;

-- --------------------
-- 6. USEFUL QUERIES
-- --------------------

-- List all books with availability
SELECT * FROM Books;

-- List all issued books
SELECT * FROM View_IssuedBooks;

-- Find which student issued which book
SELECT s.name, b.title
FROM IssuedBooks i 
JOIN Students s ON i.student_id = s.student_id
JOIN Books b ON i.book_id = b.book_id;

-- Count total issued books
SELECT COUNT(*) AS total_issued FROM IssuedBooks;

-- Most issued books
SELECT b.title, COUNT(*) AS total_issues
FROM IssuedBooks i
JOIN Books b ON i.book_id = b.book_id
GROUP BY b.title
ORDER BY total_issues DESC;
