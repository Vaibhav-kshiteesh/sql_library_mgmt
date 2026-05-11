# Normalization Notes

## First Normal Form

- Each table stores atomic values only.
- Repeating author names are moved out of `books` into `authors` and
  `book_authors`.
- Multiple physical copies are stored in `book_copies`, not repeated columns
  inside `books`.

## Second Normal Form

- Bridge table `book_authors` uses a composite key of `book_id` and `author_id`.
- Non-key attributes depend on the full primary key.
- Product-like book details are separated from transaction-like loan details.

## Third Normal Form

- Category details are stored in `categories`.
- Publisher details are stored in `publishers`.
- Region-like shelf/copy details are not mixed with student or loan records.
- Fines are stored separately from loans because fine payment status can change
  independently after a book is returned.

## Why This Design Is Useful

- Reduces duplicate data.
- Keeps borrowing history even when a book copy becomes available again.
- Supports reporting on books, copies, students, fines, and reservations.
- Makes constraints easier to enforce with primary keys, foreign keys, unique
  keys, and check constraints.
