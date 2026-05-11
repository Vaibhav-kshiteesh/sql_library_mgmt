from __future__ import annotations

import csv
import sqlite3
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATABASE_DIR = ROOT / "database"
REPORTS_DIR = ROOT / "reports"
DB_PATH = DATABASE_DIR / "library_management_demo.sqlite"


def main() -> None:
    DATABASE_DIR.mkdir(parents=True, exist_ok=True)
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)
    if DB_PATH.exists():
        DB_PATH.unlink()

    connection = sqlite3.connect(DB_PATH)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA foreign_keys = ON")
    build_schema(connection)
    seed_data(connection)
    run_reports(connection)
    write_summary(connection)
    connection.close()

    print("Library management verification completed.")
    print(f"database: {DB_PATH}")
    print(f"reports: {REPORTS_DIR}")


def build_schema(connection: sqlite3.Connection) -> None:
    connection.executescript(
        """
        CREATE TABLE students (
            student_id INTEGER PRIMARY KEY AUTOINCREMENT,
            roll_no TEXT NOT NULL UNIQUE,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            phone TEXT,
            department TEXT NOT NULL,
            year_of_study INTEGER NOT NULL CHECK (year_of_study BETWEEN 1 AND 5),
            status TEXT NOT NULL DEFAULT 'ACTIVE'
                CHECK (status IN ('ACTIVE', 'INACTIVE', 'GRADUATED'))
        );

        CREATE TABLE staff (
            staff_id INTEGER PRIMARY KEY AUTOINCREMENT,
            staff_name TEXT NOT NULL,
            role TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            status TEXT NOT NULL DEFAULT 'ACTIVE'
                CHECK (status IN ('ACTIVE', 'INACTIVE'))
        );

        CREATE TABLE categories (
            category_id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_name TEXT NOT NULL UNIQUE
        );

        CREATE TABLE publishers (
            publisher_id INTEGER PRIMARY KEY AUTOINCREMENT,
            publisher_name TEXT NOT NULL UNIQUE,
            city TEXT
        );

        CREATE TABLE authors (
            author_id INTEGER PRIMARY KEY AUTOINCREMENT,
            author_name TEXT NOT NULL UNIQUE
        );

        CREATE TABLE books (
            book_id INTEGER PRIMARY KEY AUTOINCREMENT,
            isbn TEXT NOT NULL UNIQUE,
            title TEXT NOT NULL,
            category_id INTEGER NOT NULL,
            publisher_id INTEGER NOT NULL,
            publication_year INTEGER NOT NULL CHECK (publication_year BETWEEN 1900 AND 2030),
            language TEXT NOT NULL DEFAULT 'English',
            edition TEXT,
            shelf_location TEXT NOT NULL,
            FOREIGN KEY (category_id) REFERENCES categories(category_id),
            FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
        );

        CREATE TABLE book_authors (
            book_id INTEGER NOT NULL,
            author_id INTEGER NOT NULL,
            PRIMARY KEY (book_id, author_id),
            FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
            FOREIGN KEY (author_id) REFERENCES authors(author_id)
        );

        CREATE TABLE book_copies (
            copy_id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            accession_no TEXT NOT NULL UNIQUE,
            copy_status TEXT NOT NULL DEFAULT 'AVAILABLE'
                CHECK (copy_status IN ('AVAILABLE', 'ISSUED', 'RESERVED', 'LOST', 'DAMAGED')),
            purchase_date TEXT NOT NULL,
            price REAL NOT NULL CHECK (price >= 0),
            FOREIGN KEY (book_id) REFERENCES books(book_id)
        );

        CREATE TABLE loans (
            loan_id INTEGER PRIMARY KEY AUTOINCREMENT,
            copy_id INTEGER NOT NULL,
            student_id INTEGER NOT NULL,
            issued_by INTEGER NOT NULL,
            issue_date TEXT NOT NULL,
            due_date TEXT NOT NULL,
            return_date TEXT,
            loan_status TEXT NOT NULL DEFAULT 'ACTIVE'
                CHECK (loan_status IN ('ACTIVE', 'RETURNED', 'OVERDUE', 'LOST')),
            FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id),
            FOREIGN KEY (student_id) REFERENCES students(student_id),
            FOREIGN KEY (issued_by) REFERENCES staff(staff_id),
            CHECK (due_date >= issue_date),
            CHECK (return_date IS NULL OR return_date >= issue_date)
        );

        CREATE TABLE fines (
            fine_id INTEGER PRIMARY KEY AUTOINCREMENT,
            loan_id INTEGER NOT NULL UNIQUE,
            fine_amount REAL NOT NULL DEFAULT 0 CHECK (fine_amount >= 0),
            paid_amount REAL NOT NULL DEFAULT 0 CHECK (paid_amount >= 0),
            payment_status TEXT NOT NULL DEFAULT 'UNPAID'
                CHECK (payment_status IN ('UNPAID', 'PARTIAL', 'PAID', 'WAIVED')),
            assessed_on TEXT NOT NULL,
            paid_on TEXT,
            FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
        );

        CREATE TABLE reservations (
            reservation_id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            student_id INTEGER NOT NULL,
            reservation_date TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'WAITING'
                CHECK (status IN ('WAITING', 'FULFILLED', 'CANCELLED', 'EXPIRED')),
            FOREIGN KEY (book_id) REFERENCES books(book_id),
            FOREIGN KEY (student_id) REFERENCES students(student_id)
        );

        CREATE VIEW vw_book_inventory AS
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
        """
    )


def seed_data(connection: sqlite3.Connection) -> None:
    connection.executescript(
        """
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
        ('Database Systems'), ('Programming'), ('Data Science'), ('Networking'), ('Management'), ('Literature');

        INSERT INTO publishers (publisher_name, city) VALUES
        ('Pearson', 'Chennai'), ('McGraw Hill', 'New Delhi'), ('O Reilly Media', 'Mumbai'),
        ('Wiley', 'Bengaluru'), ('Oxford University Press', 'Delhi');

        INSERT INTO authors (author_name) VALUES
        ('Ramez Elmasri'), ('Shamkant Navathe'), ('Abraham Silberschatz'), ('Henry Korth'),
        ('Cay Horstmann'), ('Wes McKinney'), ('Andrew Tanenbaum'), ('Peter Drucker'),
        ('William Shakespeare'), ('Robert Martin');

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
        (1, 1), (1, 2), (2, 3), (2, 4), (3, 5), (4, 6), (5, 7), (6, 8),
        (7, 9), (8, 10), (9, 6), (9, 8), (10, 3), (10, 4);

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
        """
    )
    connection.commit()


def run_reports(connection: sqlite3.Connection) -> None:
    reports = {
        "current_loans.csv": """
            SELECT
                l.loan_id,
                s.roll_no,
                s.first_name || ' ' || s.last_name AS student_name,
                b.title,
                bc.accession_no,
                l.issue_date,
                l.due_date,
                CAST(julianday('2025-04-01') - julianday(l.due_date) AS INTEGER) AS days_overdue,
                l.loan_status
            FROM loans l
            JOIN students s ON l.student_id = s.student_id
            JOIN book_copies bc ON l.copy_id = bc.copy_id
            JOIN books b ON bc.book_id = b.book_id
            WHERE l.loan_status IN ('ACTIVE', 'OVERDUE')
            ORDER BY l.due_date
        """,
        "book_inventory.csv": """
            SELECT
                title,
                category_name,
                publisher_name,
                total_copies,
                available_copies,
                issued_copies
            FROM vw_book_inventory
            ORDER BY available_copies ASC, title
        """,
        "top_borrowed_books.csv": """
            SELECT
                b.title,
                COUNT(l.loan_id) AS borrow_count
            FROM loans l
            JOIN book_copies bc ON l.copy_id = bc.copy_id
            JOIN books b ON bc.book_id = b.book_id
            GROUP BY b.book_id, b.title
            ORDER BY borrow_count DESC, b.title
            LIMIT 5
        """,
        "overdue_loans.csv": """
            SELECT
                l.loan_id,
                s.roll_no,
                s.first_name || ' ' || s.last_name AS student_name,
                b.title,
                l.due_date,
                CAST(julianday('2025-04-01') - julianday(l.due_date) AS INTEGER) AS days_overdue
            FROM loans l
            JOIN students s ON l.student_id = s.student_id
            JOIN book_copies bc ON l.copy_id = bc.copy_id
            JOIN books b ON bc.book_id = b.book_id
            WHERE l.loan_status = 'OVERDUE'
            ORDER BY days_overdue DESC
        """,
        "student_fine_summary.csv": """
            SELECT
                s.roll_no,
                s.first_name || ' ' || s.last_name AS student_name,
                ROUND(COALESCE(SUM(f.fine_amount), 0), 2) AS total_fine,
                ROUND(COALESCE(SUM(f.paid_amount), 0), 2) AS paid_fine,
                ROUND(COALESCE(SUM(f.fine_amount - f.paid_amount), 0), 2) AS outstanding_fine
            FROM students s
            LEFT JOIN loans l ON s.student_id = l.student_id
            LEFT JOIN fines f ON l.loan_id = f.loan_id
            GROUP BY s.student_id, s.roll_no, student_name
            HAVING outstanding_fine > 0
            ORDER BY outstanding_fine DESC
        """,
    }

    for filename, query in reports.items():
        rows = connection.execute(query).fetchall()
        write_csv(REPORTS_DIR / filename, rows)


def write_csv(path: Path, rows: list[sqlite3.Row]) -> None:
    with path.open("w", newline="", encoding="utf-8") as handle:
        if not rows:
            handle.write("")
            return
        writer = csv.DictWriter(handle, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(dict(row) for row in rows)


def scalar(connection: sqlite3.Connection, query: str) -> int | float:
    return connection.execute(query).fetchone()[0]


def write_summary(connection: sqlite3.Connection) -> None:
    table_counts = {
        "students": scalar(connection, "SELECT COUNT(*) FROM students"),
        "staff": scalar(connection, "SELECT COUNT(*) FROM staff"),
        "books": scalar(connection, "SELECT COUNT(*) FROM books"),
        "book_copies": scalar(connection, "SELECT COUNT(*) FROM book_copies"),
        "loans": scalar(connection, "SELECT COUNT(*) FROM loans"),
        "active_or_overdue_loans": scalar(
            connection,
            "SELECT COUNT(*) FROM loans WHERE loan_status IN ('ACTIVE', 'OVERDUE')",
        ),
        "reservations_waiting": scalar(
            connection,
            "SELECT COUNT(*) FROM reservations WHERE status = 'WAITING'",
        ),
        "outstanding_fines": scalar(
            connection,
            "SELECT ROUND(COALESCE(SUM(fine_amount - paid_amount), 0), 2) FROM fines",
        ),
    }
    lines = [
        "# Library Management Verification Summary",
        "",
        "| Metric | Value |",
        "| --- | ---: |",
    ]
    for metric, value in table_counts.items():
        lines.append(f"| {metric} | {value} |")
    lines.extend(
        [
            "",
            "Generated reports:",
            "",
            "- current_loans.csv",
            "- book_inventory.csv",
            "- top_borrowed_books.csv",
            "- overdue_loans.csv",
            "- student_fine_summary.csv",
        ]
    )
    (REPORTS_DIR / "verification_summary.md").write_text("\n".join(lines), encoding="utf-8")


if __name__ == "__main__":
    main()
