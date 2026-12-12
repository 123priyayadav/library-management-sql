-- Library Management Database (works in MySQL and SQLite; run on an empty database)

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    branch VARCHAR(20) NOT NULL
);

CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    category VARCHAR(30) NOT NULL,
    copies INT NOT NULL CHECK (copies >= 0)
);

CREATE TABLE issues (
    issue_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    book_id INT NOT NULL,
    issue_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

INSERT INTO students VALUES (1,'Amit','CSE'), (2,'Neha','IT'), (3,'Ravi','CSE'), (4,'Sana','ECE');

INSERT INTO books VALUES
(101,'Java Basics','Programming',5),
(102,'Database Concepts','Database',3),
(103,'Data Structures','Programming',4),
(104,'Computer Networks','Networking',2);

INSERT INTO issues VALUES
(1,1,101,'2026-11-01','2026-11-10'),
(2,2,102,'2026-11-05',NULL),
(3,3,101,'2026-11-12',NULL),
(4,1,103,'2026-11-20',NULL);

-- 1. Books not yet returned (JOIN)
SELECT s.name, b.title, i.issue_date
FROM issues i
JOIN students s ON s.student_id = i.student_id
JOIN books b ON b.book_id = i.book_id
WHERE i.return_date IS NULL
ORDER BY i.issue_date;

-- 2. How many times each book was issued (LEFT JOIN, GROUP BY)
SELECT b.title, COUNT(i.issue_id) AS times_issued
FROM books b
LEFT JOIN issues i ON i.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY times_issued DESC;

-- 3. Students who issued more than one book (HAVING)
SELECT s.name, COUNT(*) AS total
FROM students s
JOIN issues i ON i.student_id = s.student_id
GROUP BY s.student_id, s.name
HAVING COUNT(*) > 1;

-- 4. Books never issued (subquery)
SELECT title FROM books
WHERE book_id NOT IN (SELECT book_id FROM issues);

-- 5. View of available copies
CREATE VIEW available_books AS
SELECT b.title,
       b.copies - COUNT(i.issue_id) AS available
FROM books b
LEFT JOIN issues i ON i.book_id = b.book_id AND i.return_date IS NULL
GROUP BY b.book_id, b.title, b.copies;

SELECT * FROM available_books;
