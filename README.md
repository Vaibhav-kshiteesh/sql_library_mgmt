# SQL-Based Library Management System

End-to-end mini project for managing books, students, borrowing, returns,
reservations, and fines using SQL.

## Project Scope

This project demonstrates a normalized relational database design with:

- Student and staff records
- Books, authors, publishers, categories, and physical copies
- Book issue and return tracking
- Reservation management
- Fine calculation and payment tracking
- SQL joins, aggregation, nested queries, constraints, views, triggers, and
  stored procedures

## Project Structure

```text
sql_library_management_system/
  sql/mysql/
    01_schema.sql
    02_sample_data.sql
    03_crud_operations.sql
    04_reporting_queries.sql
    05_views_triggers_procedures.sql
  docs/
    ERD.md
    NORMALIZATION.md
  tools/
    verify_library_system.py
  database/
  reports/
```

## Run With MySQL

Open MySQL Workbench or the MySQL CLI and run these files in order:

```sql
SOURCE sql/mysql/01_schema.sql;
SOURCE sql/mysql/02_sample_data.sql;
SOURCE sql/mysql/05_views_triggers_procedures.sql;
SOURCE sql/mysql/03_crud_operations.sql;
SOURCE sql/mysql/04_reporting_queries.sql;
```

The main database name is:

```text
library_management
```

## Local Verification Without MySQL

This workspace may not have a MySQL server running, so the project also includes
a SQLite verification script that builds an equivalent demo database and exports
report CSVs.

```powershell
python tools\verify_library_system.py
```

Generated verification outputs:

```text
database/library_management_demo.sqlite
reports/current_loans.csv
reports/book_inventory.csv
reports/top_borrowed_books.csv
reports/overdue_loans.csv
reports/student_fine_summary.csv
reports/verification_summary.md
```

## Resume-Ready Summary

SQL-Based Library Management System | Feb 2025 - Apr 2025 | Mini Project

- Built a relational database system using MySQL for managing books, students,
  staff, borrowing records, reservations, and fines.
- Implemented SQL operations including joins, aggregation, nested queries,
  constraints, views, triggers, and stored procedures.
- Applied normalization and DBMS concepts to reduce redundancy and improve
  data consistency.
- Created reporting queries for current loans, overdue books, inventory
  availability, top borrowed books, and student fine summaries.
