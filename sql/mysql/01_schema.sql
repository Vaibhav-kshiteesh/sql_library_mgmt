CREATE DATABASE IF NOT EXISTS library_management;
USE library_management;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS fines;
DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS book_authors;
DROP TABLE IF EXISTS book_copies;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS publishers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS students;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    roll_no VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20),
    department VARCHAR(80) NOT NULL,
    year_of_study INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_student_year CHECK (year_of_study BETWEEN 1 AND 5),
    CONSTRAINT chk_student_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'GRADUATED'))
) ENGINE = InnoDB;

CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    staff_name VARCHAR(120) NOT NULL,
    role VARCHAR(50) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_staff_status CHECK (status IN ('ACTIVE', 'INACTIVE'))
) ENGINE = InnoDB;

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(80)
) ENGINE = InnoDB;

CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(120) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(180) NOT NULL,
    category_id INT NOT NULL,
    publisher_id INT NOT NULL,
    publication_year INT NOT NULL,
    language VARCHAR(40) NOT NULL DEFAULT 'English',
    edition VARCHAR(40),
    shelf_location VARCHAR(30) NOT NULL,
    CONSTRAINT fk_books_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT fk_books_publisher FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id),
    CONSTRAINT chk_publication_year CHECK (publication_year BETWEEN 1900 AND 2030)
) ENGINE = InnoDB;

CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_book_authors_book FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id) REFERENCES authors(author_id)
) ENGINE = InnoDB;

CREATE TABLE book_copies (
    copy_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    accession_no VARCHAR(30) NOT NULL UNIQUE,
    copy_status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    purchase_date DATE NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_book_copies_book FOREIGN KEY (book_id) REFERENCES books(book_id),
    CONSTRAINT chk_copy_status CHECK (copy_status IN ('AVAILABLE', 'ISSUED', 'RESERVED', 'LOST', 'DAMAGED')),
    CONSTRAINT chk_copy_price CHECK (price >= 0)
) ENGINE = InnoDB;

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    copy_id INT NOT NULL,
    student_id INT NOT NULL,
    issued_by INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT fk_loans_copy FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id),
    CONSTRAINT fk_loans_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_loans_staff FOREIGN KEY (issued_by) REFERENCES staff(staff_id),
    CONSTRAINT chk_loan_status CHECK (loan_status IN ('ACTIVE', 'RETURNED', 'OVERDUE', 'LOST')),
    CONSTRAINT chk_loan_dates CHECK (due_date >= issue_date AND (return_date IS NULL OR return_date >= issue_date))
) ENGINE = InnoDB;

CREATE TABLE fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL UNIQUE,
    fine_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    paid_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
    assessed_on DATE NOT NULL,
    paid_on DATE,
    CONSTRAINT fk_fines_loan FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    CONSTRAINT chk_fine_amount CHECK (fine_amount >= 0 AND paid_amount >= 0),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('UNPAID', 'PARTIAL', 'PAID', 'WAIVED'))
) ENGINE = InnoDB;

CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    student_id INT NOT NULL,
    reservation_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'WAITING',
    CONSTRAINT fk_reservations_book FOREIGN KEY (book_id) REFERENCES books(book_id),
    CONSTRAINT fk_reservations_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT chk_reservation_status CHECK (status IN ('WAITING', 'FULFILLED', 'CANCELLED', 'EXPIRED'))
) ENGINE = InnoDB;

CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_copies_book_status ON book_copies(book_id, copy_status);
CREATE INDEX idx_loans_student_status ON loans(student_id, loan_status);
CREATE INDEX idx_loans_due_date ON loans(due_date);
CREATE INDEX idx_reservations_book_status ON reservations(book_id, status);
