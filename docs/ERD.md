# Entity Relationship Design

```mermaid
erDiagram
    STUDENTS ||--o{ LOANS : borrows
    STAFF ||--o{ LOANS : issues
    BOOKS ||--o{ BOOK_COPIES : has
    BOOK_COPIES ||--o{ LOANS : loaned_as
    LOANS ||--o| FINES : may_have
    STUDENTS ||--o{ RESERVATIONS : places
    BOOKS ||--o{ RESERVATIONS : reserved_for
    CATEGORIES ||--o{ BOOKS : classifies
    PUBLISHERS ||--o{ BOOKS : publishes
    BOOKS ||--o{ BOOK_AUTHORS : has
    AUTHORS ||--o{ BOOK_AUTHORS : writes

    STUDENTS {
      int student_id PK
      string roll_no UK
      string first_name
      string last_name
      string email UK
      string department
      int year_of_study
      string status
    }

    STAFF {
      int staff_id PK
      string staff_name
      string role
      string email UK
    }

    BOOKS {
      int book_id PK
      string isbn UK
      string title
      int category_id FK
      int publisher_id FK
      int publication_year
      string shelf_location
    }

    BOOK_COPIES {
      int copy_id PK
      int book_id FK
      string accession_no UK
      string copy_status
      date purchase_date
      decimal price
    }

    LOANS {
      int loan_id PK
      int copy_id FK
      int student_id FK
      int issued_by FK
      date issue_date
      date due_date
      date return_date
      string loan_status
    }

    FINES {
      int fine_id PK
      int loan_id FK
      decimal fine_amount
      decimal paid_amount
      string payment_status
    }
```

## Relationship Notes

- A book can have many physical copies.
- A book can have many authors, and an author can write many books, so the
  `book_authors` bridge table resolves the many-to-many relationship.
- A student can have many loans and reservations.
- A loan can have zero or one fine record.
- Physical copy status is controlled by borrowing and return workflows.
