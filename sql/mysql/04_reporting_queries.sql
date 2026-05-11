USE library_management;

-- 1. Current loan register with student and book information.
SELECT
    l.loan_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    s.roll_no,
    b.title,
    bc.accession_no,
    l.issue_date,
    l.due_date,
    DATEDIFF(CURRENT_DATE, l.due_date) AS days_overdue,
    l.loan_status
FROM loans l
JOIN students s ON l.student_id = s.student_id
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
WHERE l.loan_status IN ('ACTIVE', 'OVERDUE')
ORDER BY l.due_date;

-- 2. Inventory summary by book.
SELECT
    b.title,
    c.category_name,
    COUNT(bc.copy_id) AS total_copies,
    SUM(CASE WHEN bc.copy_status = 'AVAILABLE' THEN 1 ELSE 0 END) AS available_copies,
    SUM(CASE WHEN bc.copy_status = 'ISSUED' THEN 1 ELSE 0 END) AS issued_copies,
    SUM(CASE WHEN bc.copy_status IN ('DAMAGED', 'LOST') THEN 1 ELSE 0 END) AS unavailable_copies
FROM books b
JOIN categories c ON b.category_id = c.category_id
JOIN book_copies bc ON b.book_id = bc.book_id
GROUP BY b.book_id, b.title, c.category_name
ORDER BY available_copies ASC, b.title;

-- 3. Top borrowed books using aggregation.
SELECT
    b.title,
    COUNT(l.loan_id) AS borrow_count
FROM loans l
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY borrow_count DESC, b.title
LIMIT 5;

-- 4. Students with unpaid fines.
SELECT
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    ROUND(SUM(f.fine_amount - f.paid_amount), 2) AS outstanding_fine
FROM fines f
JOIN loans l ON f.loan_id = l.loan_id
JOIN students s ON l.student_id = s.student_id
WHERE f.payment_status IN ('UNPAID', 'PARTIAL')
GROUP BY s.student_id, s.roll_no, student_name
HAVING outstanding_fine > 0
ORDER BY outstanding_fine DESC;

-- 5. Nested query: books with above-average borrow count.
SELECT
    borrowed.title,
    borrowed.borrow_count
FROM (
    SELECT
        b.book_id,
        b.title,
        COUNT(l.loan_id) AS borrow_count
    FROM books b
    JOIN book_copies bc ON b.book_id = bc.book_id
    LEFT JOIN loans l ON bc.copy_id = l.copy_id
    GROUP BY b.book_id, b.title
) borrowed
WHERE borrowed.borrow_count > (
    SELECT AVG(book_loan_count)
    FROM (
        SELECT COUNT(l2.loan_id) AS book_loan_count
        FROM books b2
        JOIN book_copies bc2 ON b2.book_id = bc2.book_id
        LEFT JOIN loans l2 ON bc2.copy_id = l2.copy_id
        GROUP BY b2.book_id
    ) avg_counts
)
ORDER BY borrowed.borrow_count DESC;

-- 6. Reservation waiting list.
SELECT
    r.reservation_id,
    b.title,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    r.reservation_date,
    r.status
FROM reservations r
JOIN books b ON r.book_id = b.book_id
JOIN students s ON r.student_id = s.student_id
WHERE r.status = 'WAITING'
ORDER BY r.reservation_date;

-- 7. Department-wise borrowing activity.
SELECT
    s.department,
    COUNT(l.loan_id) AS loans_count,
    COUNT(DISTINCT s.student_id) AS students_with_loans
FROM loans l
JOIN students s ON l.student_id = s.student_id
GROUP BY s.department
ORDER BY loans_count DESC;
