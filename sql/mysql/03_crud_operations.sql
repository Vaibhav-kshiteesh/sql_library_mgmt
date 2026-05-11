USE library_management;

-- CREATE: add a new student.
INSERT INTO students (
    roll_no, first_name, last_name, email, phone, department, year_of_study
) VALUES (
    'CSE25011', 'Nikhil', 'Kapoor', 'nikhil.kapoor@example.com', '9876500021',
    'Computer Science', 1
);

-- READ: search available database books with authors.
SELECT
    b.book_id,
    b.title,
    b.isbn,
    c.category_name,
    GROUP_CONCAT(a.author_name ORDER BY a.author_name SEPARATOR ', ') AS authors,
    COUNT(CASE WHEN bc.copy_status = 'AVAILABLE' THEN 1 END) AS available_copies
FROM books b
JOIN categories c ON b.category_id = c.category_id
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors a ON ba.author_id = a.author_id
JOIN book_copies bc ON b.book_id = bc.book_id
WHERE c.category_name = 'Database Systems'
GROUP BY b.book_id, b.title, b.isbn, c.category_name
HAVING available_copies > 0;

-- UPDATE: update a student's contact number.
UPDATE students
SET phone = '9876500999'
WHERE roll_no = 'CSE25011';

-- DELETE: cancel an unfulfilled reservation instead of physically deleting history.
UPDATE reservations
SET status = 'CANCELLED'
WHERE reservation_id = 1
  AND status = 'WAITING';

-- Transaction example: issue an available copy to a student.
START TRANSACTION;

SET @issued_copy_id := NULL;

SELECT bc.copy_id INTO @issued_copy_id
FROM book_copies bc
JOIN books b ON bc.book_id = b.book_id
WHERE b.isbn = '9780136086208'
  AND bc.copy_status = 'AVAILABLE'
LIMIT 1;

INSERT INTO loans (copy_id, student_id, issued_by, issue_date, due_date, loan_status)
SELECT
    @issued_copy_id,
    s.student_id,
    1 AS issued_by,
    CURRENT_DATE AS issue_date,
    DATE_ADD(CURRENT_DATE, INTERVAL 14 DAY) AS due_date,
    'ACTIVE' AS loan_status
FROM students s
WHERE s.roll_no = 'CSE25011'
  AND @issued_copy_id IS NOT NULL;

UPDATE book_copies
SET copy_status = 'ISSUED'
WHERE copy_id = @issued_copy_id;

COMMIT;

-- Return workflow example.
UPDATE loans
SET return_date = CURRENT_DATE,
    loan_status = 'RETURNED'
WHERE loan_id = 1;

UPDATE book_copies bc
JOIN loans l ON bc.copy_id = l.copy_id
SET bc.copy_status = 'AVAILABLE'
WHERE l.loan_id = 1;
