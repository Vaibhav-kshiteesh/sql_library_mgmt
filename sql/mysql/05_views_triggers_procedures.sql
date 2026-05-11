USE library_management;

DROP VIEW IF EXISTS vw_student_fine_status;
DROP VIEW IF EXISTS vw_current_loans;
DROP VIEW IF EXISTS vw_book_inventory;

CREATE OR REPLACE VIEW vw_book_inventory AS
SELECT
    b.book_id,
    b.isbn,
    b.title,
    c.category_name,
    p.publisher_name,
    COUNT(bc.copy_id) AS total_copies,
    SUM(CASE WHEN bc.copy_status = 'AVAILABLE' THEN 1 ELSE 0 END) AS available_copies,
    SUM(CASE WHEN bc.copy_status = 'ISSUED' THEN 1 ELSE 0 END) AS issued_copies
FROM books b
JOIN categories c ON b.category_id = c.category_id
JOIN publishers p ON b.publisher_id = p.publisher_id
JOIN book_copies bc ON b.book_id = bc.book_id
GROUP BY b.book_id, b.isbn, b.title, c.category_name, p.publisher_name;

CREATE OR REPLACE VIEW vw_current_loans AS
SELECT
    l.loan_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    b.title,
    bc.accession_no,
    l.issue_date,
    l.due_date,
    l.loan_status
FROM loans l
JOIN students s ON l.student_id = s.student_id
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
WHERE l.loan_status IN ('ACTIVE', 'OVERDUE');

CREATE OR REPLACE VIEW vw_student_fine_status AS
SELECT
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    COALESCE(SUM(f.fine_amount), 0) AS total_fine,
    COALESCE(SUM(f.paid_amount), 0) AS paid_fine,
    COALESCE(SUM(f.fine_amount - f.paid_amount), 0) AS outstanding_fine
FROM students s
LEFT JOIN loans l ON s.student_id = l.student_id
LEFT JOIN fines f ON l.loan_id = f.loan_id
GROUP BY s.student_id, s.roll_no, student_name;

DELIMITER //

DROP TRIGGER IF EXISTS trg_before_loan_insert//
DROP TRIGGER IF EXISTS trg_after_loan_insert//
DROP TRIGGER IF EXISTS trg_after_loan_return//
DROP PROCEDURE IF EXISTS sp_issue_book//
DROP PROCEDURE IF EXISTS sp_return_book//
DROP PROCEDURE IF EXISTS sp_search_books//

CREATE TRIGGER trg_before_loan_insert
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
    DECLARE current_status VARCHAR(20);

    SELECT copy_status INTO current_status
    FROM book_copies
    WHERE copy_id = NEW.copy_id;

    IF current_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy is not available for issue';
    END IF;
END//

CREATE TRIGGER trg_after_loan_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    IF NEW.loan_status = 'ACTIVE' THEN
        UPDATE book_copies
        SET copy_status = 'ISSUED'
        WHERE copy_id = NEW.copy_id;
    END IF;
END//

CREATE TRIGGER trg_after_loan_return
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF NEW.loan_status = 'RETURNED' AND OLD.loan_status <> 'RETURNED' THEN
        UPDATE book_copies
        SET copy_status = 'AVAILABLE'
        WHERE copy_id = NEW.copy_id;
    END IF;
END//

CREATE PROCEDURE sp_issue_book (
    IN p_copy_id INT,
    IN p_student_id INT,
    IN p_staff_id INT,
    IN p_issue_date DATE
)
BEGIN
    INSERT INTO loans (copy_id, student_id, issued_by, issue_date, due_date, loan_status)
    VALUES (p_copy_id, p_student_id, p_staff_id, p_issue_date, DATE_ADD(p_issue_date, INTERVAL 14 DAY), 'ACTIVE');
END//

CREATE PROCEDURE sp_return_book (
    IN p_loan_id INT,
    IN p_return_date DATE
)
BEGIN
    DECLARE v_due_date DATE;
    DECLARE v_days_late INT DEFAULT 0;

    SELECT due_date INTO v_due_date
    FROM loans
    WHERE loan_id = p_loan_id;

    SET v_days_late = GREATEST(DATEDIFF(p_return_date, v_due_date), 0);

    UPDATE loans
    SET return_date = p_return_date,
        loan_status = 'RETURNED'
    WHERE loan_id = p_loan_id;

    IF v_days_late > 0 THEN
        INSERT INTO fines (loan_id, fine_amount, paid_amount, payment_status, assessed_on)
        VALUES (p_loan_id, v_days_late * 5.00, 0.00, 'UNPAID', p_return_date)
        ON DUPLICATE KEY UPDATE
            fine_amount = v_days_late * 5.00,
            payment_status = IF(paid_amount >= v_days_late * 5.00, 'PAID', 'UNPAID'),
            assessed_on = p_return_date;
    END IF;
END//

CREATE PROCEDURE sp_search_books (IN p_keyword VARCHAR(120))
BEGIN
    SELECT
        b.book_id,
        b.title,
        b.isbn,
        c.category_name,
        GROUP_CONCAT(a.author_name ORDER BY a.author_name SEPARATOR ', ') AS authors,
        inv.available_copies
    FROM books b
    JOIN categories c ON b.category_id = c.category_id
    JOIN book_authors ba ON b.book_id = ba.book_id
    JOIN authors a ON ba.author_id = a.author_id
    JOIN vw_book_inventory inv ON b.book_id = inv.book_id
    WHERE b.title LIKE CONCAT('%', p_keyword, '%')
       OR b.isbn LIKE CONCAT('%', p_keyword, '%')
       OR a.author_name LIKE CONCAT('%', p_keyword, '%')
       OR c.category_name LIKE CONCAT('%', p_keyword, '%')
    GROUP BY b.book_id, b.title, b.isbn, c.category_name, inv.available_copies;
END//

DELIMITER ;
