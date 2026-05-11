USE library_management;

INSERT INTO students (roll_no, first_name, last_name, email, phone, department, year_of_study, status) VALUES
('CSE25001', 'Aarav', 'Sharma', 'aarav.sharma@example.com', '9876500011', 'Computer Science', 2, 'ACTIVE'),
('CSE25002', 'Diya', 'Nair', 'diya.nair@example.com', '9876500012', 'Computer Science', 3, 'ACTIVE'),
('ECE25003', 'Vivaan', 'Reddy', 'vivaan.reddy@example.com', '9876500013', 'Electronics', 1, 'ACTIVE'),
('MEC25004', 'Ananya', 'Patel', 'ananya.patel@example.com', '9876500014', 'Mechanical', 4, 'ACTIVE'),
('CIV25005', 'Ishaan', 'Gupta', 'ishaan.gupta@example.com', '9876500015', 'Civil', 2, 'ACTIVE'),
('EEE25006', 'Kavya', 'Rao', 'kavya.rao@example.com', '9876500016', 'Electrical', 3, 'ACTIVE'),
('CSE25007', 'Arjun', 'Mehta', 'arjun.mehta@example.com', '9876500017', 'Computer Science', 1, 'ACTIVE'),
('MBA25008', 'Myra', 'Das', 'myra.das@example.com', '9876500018', 'Management', 2, 'ACTIVE'),
('CSE25009', 'Sai', 'Khan', 'sai.khan@example.com', '9876500019', 'Computer Science', 4, 'ACTIVE'),
('ECE25010', 'Riya', 'Joshi', 'riya.joshi@example.com', '9876500020', 'Electronics', 2, 'ACTIVE');

INSERT INTO staff (staff_name, role, email, status) VALUES
('Meera Iyer', 'Librarian', 'meera.iyer@example.com', 'ACTIVE'),
('Rohan Verma', 'Assistant Librarian', 'rohan.verma@example.com', 'ACTIVE'),
('Neha Singh', 'Library Admin', 'neha.singh@example.com', 'ACTIVE');

INSERT INTO categories (category_name) VALUES
('Database Systems'),
('Programming'),
('Data Science'),
('Networking'),
('Management'),
('Literature');

INSERT INTO publishers (publisher_name, city) VALUES
('Pearson', 'Chennai'),
('McGraw Hill', 'New Delhi'),
('O Reilly Media', 'Mumbai'),
('Wiley', 'Bengaluru'),
('Oxford University Press', 'Delhi');

INSERT INTO authors (author_name) VALUES
('Ramez Elmasri'),
('Shamkant Navathe'),
('Abraham Silberschatz'),
('Henry Korth'),
('Cay Horstmann'),
('Wes McKinney'),
('Andrew Tanenbaum'),
('Peter Drucker'),
('William Shakespeare'),
('Robert Martin');

INSERT INTO books (isbn, title, category_id, publisher_id, publication_year, language, edition, shelf_location) VALUES
('9780136086208', 'Fundamentals of Database Systems', 1, 1, 2016, 'English', '7th', 'DB-A1'),
('9780073523323', 'Database System Concepts', 1, 2, 2019, 'English', '7th', 'DB-A2'),
('9780135166307', 'Core Java Volume I', 2, 1, 2021, 'English', '12th', 'PR-B1'),
('9781491957660', 'Python for Data Analysis', 3, 3, 2022, 'English', '3rd', 'DS-C1'),
('9780132126953', 'Computer Networks', 4, 1, 2011, 'English', '5th', 'NW-D1'),
('9780060833459', 'The Effective Executive', 5, 5, 2006, 'English', 'Reprint', 'MG-E1'),
('9780743477123', 'Hamlet', 6, 5, 2003, 'English', 'Classic', 'LT-F1'),
('9780132350884', 'Clean Code', 2, 1, 2008, 'English', '1st', 'PR-B2'),
('9781119795789', 'Data Science for Business', 3, 4, 2021, 'English', '2nd', 'DS-C2'),
('9789352603804', 'Operating System Concepts', 2, 2, 2018, 'English', '10th', 'PR-B3');

INSERT INTO book_authors (book_id, author_id) VALUES
(1, 1), (1, 2),
(2, 3), (2, 4),
(3, 5),
(4, 6),
(5, 7),
(6, 8),
(7, 9),
(8, 10),
(9, 6), (9, 8),
(10, 3), (10, 4);

INSERT INTO book_copies (book_id, accession_no, copy_status, purchase_date, price) VALUES
(1, 'ACC-DB-001', 'ISSUED', '2024-06-12', 780.00),
(1, 'ACC-DB-002', 'AVAILABLE', '2024-06-12', 780.00),
(2, 'ACC-DB-003', 'ISSUED', '2024-07-02', 850.00),
(2, 'ACC-DB-004', 'AVAILABLE', '2024-07-02', 850.00),
(3, 'ACC-PR-005', 'AVAILABLE', '2024-08-15', 920.00),
(3, 'ACC-PR-006', 'ISSUED', '2024-08-15', 920.00),
(4, 'ACC-DS-007', 'ISSUED', '2024-08-20', 1150.00),
(4, 'ACC-DS-008', 'AVAILABLE', '2024-08-20', 1150.00),
(5, 'ACC-NW-009', 'AVAILABLE', '2024-09-01', 760.00),
(6, 'ACC-MG-010', 'AVAILABLE', '2024-09-05', 540.00),
(7, 'ACC-LT-011', 'AVAILABLE', '2024-09-08', 350.00),
(8, 'ACC-PR-012', 'ISSUED', '2024-10-01', 980.00),
(8, 'ACC-PR-013', 'AVAILABLE', '2024-10-01', 980.00),
(9, 'ACC-DS-014', 'AVAILABLE', '2024-10-11', 1090.00),
(9, 'ACC-DS-015', 'ISSUED', '2024-10-11', 1090.00),
(10, 'ACC-OS-016', 'AVAILABLE', '2024-10-20', 820.00),
(10, 'ACC-OS-017', 'ISSUED', '2024-10-20', 820.00),
(5, 'ACC-NW-018', 'DAMAGED', '2024-09-01', 760.00);

INSERT INTO loans (copy_id, student_id, issued_by, issue_date, due_date, return_date, loan_status) VALUES
(1, 1, 1, '2025-03-15', '2025-03-29', NULL, 'ACTIVE'),
(3, 2, 1, '2025-03-12', '2025-03-26', NULL, 'OVERDUE'),
(6, 3, 2, '2025-03-20', '2025-04-03', NULL, 'ACTIVE'),
(7, 4, 2, '2025-03-05', '2025-03-19', NULL, 'OVERDUE'),
(12, 5, 1, '2025-03-18', '2025-04-01', NULL, 'ACTIVE'),
(15, 6, 3, '2025-03-10', '2025-03-24', NULL, 'OVERDUE'),
(17, 7, 3, '2025-03-22', '2025-04-05', NULL, 'ACTIVE'),
(2, 8, 2, '2025-02-01', '2025-02-15', '2025-02-13', 'RETURNED'),
(5, 9, 1, '2025-02-10', '2025-02-24', '2025-02-26', 'RETURNED'),
(8, 10, 2, '2025-02-15', '2025-03-01', '2025-03-01', 'RETURNED');

INSERT INTO fines (loan_id, fine_amount, paid_amount, payment_status, assessed_on, paid_on) VALUES
(9, 20.00, 20.00, 'PAID', '2025-02-26', '2025-02-27'),
(2, 45.00, 0.00, 'UNPAID', '2025-03-31', NULL),
(4, 60.00, 20.00, 'PARTIAL', '2025-03-31', NULL),
(6, 35.00, 0.00, 'UNPAID', '2025-03-31', NULL);

INSERT INTO reservations (book_id, student_id, reservation_date, status) VALUES
(1, 10, '2025-03-24', 'WAITING'),
(4, 2, '2025-03-25', 'WAITING'),
(8, 3, '2025-03-26', 'WAITING'),
(9, 8, '2025-03-27', 'WAITING'),
(2, 5, '2025-03-28', 'CANCELLED');
