/*
    Project: Library Management System
    Database platform: Microsoft SQL Server (T-SQL)
    Language: English comments; Persian sample data

    IMPORTANT:
    - This script does NOT drop or delete the database or its tables.
    - It creates the database and tables only when they do not already exist.
    - Sample rows are inserted only when matching records are not already present.
    - UPDATE and DELETE examples are commented out so they do not change data accidentally.
    - The ISBN values below are illustrative sample identifiers, not verified ISBNs.
*/

/*==============================================================
  1. CREATE THE DATABASE (only if it does not already exist)
==============================================================*/
IF DB_ID(N'LibraryManagementSystem') IS NULL
BEGIN
    CREATE DATABASE LibraryManagementSystem;
END;
GO

USE LibraryManagementSystem;
GO

/*==============================================================
  2. CREATE THE TABLES
==============================================================*/

-- 2.1 Genres: categories used to classify books.
IF OBJECT_ID(N'dbo.Genres', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Genres
    (
        genre_id INT IDENTITY(1,1) PRIMARY KEY,
        genre_name NVARCHAR(100) NOT NULL UNIQUE
    );
END;
GO

-- 2.2 Writers: people who wrote the books.
IF OBJECT_ID(N'dbo.Writers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Writers
    (
        writer_id INT IDENTITY(1,1) PRIMARY KEY,
        first_name NVARCHAR(50) NOT NULL,
        last_name NVARCHAR(50) NOT NULL
    );
END;
GO

-- 2.3 Readers: people registered with the library.
IF OBJECT_ID(N'dbo.Readers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Readers
    (
        reader_id INT IDENTITY(1,1) PRIMARY KEY,
        full_name NVARCHAR(120) NOT NULL,
        phone VARCHAR(20) NULL,
        registration_date DATE NOT NULL
    );
END;
GO

-- 2.4 Publishers: companies that publish books.
IF OBJECT_ID(N'dbo.Publishers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Publishers
    (
        publisher_id INT IDENTITY(1,1) PRIMARY KEY,
        publisher_name NVARCHAR(120) NOT NULL,
        country NVARCHAR(60) NULL
    );
END;
GO

-- 2.5 LibraryBooks: book details and links to genres and publishers.
IF OBJECT_ID(N'dbo.LibraryBooks', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LibraryBooks
    (
        book_id INT IDENTITY(1,1) PRIMARY KEY,
        title NVARCHAR(200) NOT NULL,
        isbn VARCHAR(20) NULL UNIQUE,
        publication_year INT NULL,
        genre_id INT NULL,
        publisher_id INT NULL,
        CONSTRAINT FK_LibraryBooks_Genres
            FOREIGN KEY (genre_id) REFERENCES dbo.Genres(genre_id)
            ON DELETE SET NULL,
        CONSTRAINT FK_LibraryBooks_Publishers
            FOREIGN KEY (publisher_id) REFERENCES dbo.Publishers(publisher_id)
            ON DELETE SET NULL
    );
END;
GO

-- 2.6 BookWriters: junction table for the many-to-many book/writer relationship.
IF OBJECT_ID(N'dbo.BookWriters', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BookWriters
    (
        book_id INT NOT NULL,
        writer_id INT NOT NULL,
        CONSTRAINT PK_BookWriters PRIMARY KEY (book_id, writer_id),
        CONSTRAINT FK_BookWriters_LibraryBooks
            FOREIGN KEY (book_id) REFERENCES dbo.LibraryBooks(book_id)
            ON DELETE CASCADE,
        CONSTRAINT FK_BookWriters_Writers
            FOREIGN KEY (writer_id) REFERENCES dbo.Writers(writer_id)
            ON DELETE CASCADE
    );
END;
GO

-- 2.7 BorrowingRecords: borrowing and return information.
IF OBJECT_ID(N'dbo.BorrowingRecords', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BorrowingRecords
    (
        record_id INT IDENTITY(1,1) PRIMARY KEY,
        reader_id INT NOT NULL,
        book_id INT NOT NULL,
        borrow_date DATE NOT NULL,
        due_date DATE NOT NULL,
        return_date DATE NULL,
        CONSTRAINT FK_BorrowingRecords_Readers
            FOREIGN KEY (reader_id) REFERENCES dbo.Readers(reader_id),
        CONSTRAINT FK_BorrowingRecords_LibraryBooks
            FOREIGN KEY (book_id) REFERENCES dbo.LibraryBooks(book_id)
    );
END;
GO

/*==============================================================
  3. INSERT PERSIAN SAMPLE DATA
  These inserts use NOT EXISTS checks to avoid adding the same
  sample records again when this script is rerun.
==============================================================*/

-- 3.1 Insert genres.
INSERT INTO dbo.Genres (genre_name)
SELECT S.genre_name
FROM (VALUES
    (N'رمان'),
    (N'تاریخی'),
    (N'علمی'),
    (N'روانشناسی'),
    (N'ادبیات')
) AS S(genre_name)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.Genres AS G WHERE G.genre_name = S.genre_name
);
GO

-- 3.2 Insert writers. The additional writers correct the sample
-- author relationships for "چشم‌هایش" and "تاریخ بیهقی".
INSERT INTO dbo.Writers (first_name, last_name)
SELECT S.first_name, S.last_name
FROM (VALUES
    (N'صادق', N'هدایت'),
    (N'محمود', N'دولت‌آبادی'),
    (N'سیمین', N'دانشور'),
    (N'هوشنگ', N'مرادی کرمانی'),
    (N'جلال', N'آل احمد'),
    (N'بزرگ', N'علوی'),
    (N'ابوالفضل', N'بیهقی')
) AS S(first_name, last_name)
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Writers AS W
    WHERE W.first_name = S.first_name AND W.last_name = S.last_name
);
GO

-- 3.3 Insert publishers.
INSERT INTO dbo.Publishers (publisher_name, country)
SELECT S.publisher_name, S.country
FROM (VALUES
    (N'نشر چشمه', N'ایران'),
    (N'انتشارات امیرکبیر', N'ایران'),
    (N'نشر نیلوفر', N'ایران'),
    (N'انتشارات نگاه', N'ایران'),
    (N'نشر مرکز', N'ایران')
) AS S(publisher_name, country)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.Publishers AS P WHERE P.publisher_name = S.publisher_name
);
GO

-- 3.4 Insert readers.
INSERT INTO dbo.Readers (full_name, phone, registration_date)
SELECT S.full_name, S.phone, S.registration_date
FROM (VALUES
    (N'علی رضایی', '09120000001', CONVERT(date, '2026-01-10')),
    (N'مریم احمدی', '09120000002', CONVERT(date, '2026-01-12')),
    (N'محمد کریمی', '09120000003', CONVERT(date, '2026-02-05')),
    (N'زهرا حسینی', '09120000004', CONVERT(date, '2026-02-15')),
    (N'امیر محمدی', '09120000005', CONVERT(date, '2026-03-01'))
) AS S(full_name, phone, registration_date)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.Readers AS R WHERE R.phone = S.phone
);
GO

-- 3.5 Insert books by looking up their genre and publisher names.
-- NULL is used for the publication year of Tarikh-e Beyhaqi because
-- the original work dates to the 11th century; a modern edition year
-- was not specified in the sample data.
INSERT INTO dbo.LibraryBooks
    (title, isbn, publication_year, genre_id, publisher_id)
SELECT
    S.title,
    S.isbn,
    S.publication_year,
    G.genre_id,
    P.publisher_id
FROM (VALUES
    (N'بوف کور',          '9786001000001', 1937, N'رمان',    N'نشر نیلوفر'),
    (N'کلیدر',            '9786001000002', 1977, N'رمان',    N'نشر چشمه'),
    (N'سووشون',           '9786001000003', 1969, N'رمان',    N'انتشارات امیرکبیر'),
    (N'قصه‌های مجید',     '9786001000004', 1973, N'ادبیات',  N'انتشارات نگاه'),
    (N'مدیر مدرسه',       '9786001000005', 1958, N'ادبیات',  N'انتشارات امیرکبیر'),
    (N'چشم‌هایش',         '9786001000006', 1952, N'رمان',    N'نشر مرکز'),
    (N'تاریخ بیهقی',      '9786001000007', NULL, N'تاریخی', N'انتشارات نگاه')
) AS S(title, isbn, publication_year, genre_name, publisher_name)
INNER JOIN dbo.Genres AS G ON G.genre_name = S.genre_name
CROSS APPLY
(
    SELECT TOP (1) publisher_id
    FROM dbo.Publishers
    WHERE publisher_name = S.publisher_name
    ORDER BY publisher_id
) AS P
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.LibraryBooks AS B WHERE B.isbn = S.isbn
);
GO

-- 3.6 Link each book to its writer.
INSERT INTO dbo.BookWriters (book_id, writer_id)
SELECT B.book_id, W.writer_id
FROM (VALUES
    ('9786001000001', N'صادق', N'هدایت'),
    ('9786001000002', N'محمود', N'دولت‌آبادی'),
    ('9786001000003', N'سیمین', N'دانشور'),
    ('9786001000004', N'هوشنگ', N'مرادی کرمانی'),
    ('9786001000005', N'جلال', N'آل احمد'),
    ('9786001000006', N'بزرگ', N'علوی'),
    ('9786001000007', N'ابوالفضل', N'بیهقی')
) AS S(isbn, first_name, last_name)
INNER JOIN dbo.LibraryBooks AS B ON B.isbn = S.isbn
CROSS APPLY
(
    SELECT TOP (1) writer_id
    FROM dbo.Writers
    WHERE first_name = S.first_name AND last_name = S.last_name
    ORDER BY writer_id
) AS W
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.BookWriters AS BW
    WHERE BW.book_id = B.book_id AND BW.writer_id = W.writer_id
);
GO

-- 3.7 Insert borrowing records, matching readers by phone and books by ISBN.
INSERT INTO dbo.BorrowingRecords
    (reader_id, book_id, borrow_date, due_date, return_date)
SELECT R.reader_id, B.book_id, S.borrow_date, S.due_date, S.return_date
FROM (VALUES
    ('09120000001', '9786001000001', CONVERT(date, '2026-12-01'), CONVERT(date, '2026-12-15'), CONVERT(date, '2026-12-10')),
    ('09120000002', '9786001000002', CONVERT(date, '2026-12-05'), CONVERT(date, '2026-12-19'), CAST(NULL AS date)),
    ('09120000003', '9786001000003', CONVERT(date, '2026-12-07'), CONVERT(date, '2026-12-21'), CAST(NULL AS date)),
    ('09120000004', '9786001000004', CONVERT(date, '2026-12-10'), CONVERT(date, '2026-12-24'), CONVERT(date, '2026-12-18')),
    ('09120000005', '9786001000005', CONVERT(date, '2026-12-12'), CONVERT(date, '2026-12-26'), CAST(NULL AS date))
) AS S(phone, isbn, borrow_date, due_date, return_date)
CROSS APPLY
(
    SELECT TOP (1) reader_id
    FROM dbo.Readers
    WHERE phone = S.phone
    ORDER BY reader_id
) AS R
INNER JOIN dbo.LibraryBooks AS B ON B.isbn = S.isbn
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.BorrowingRecords AS BR
    WHERE BR.reader_id = R.reader_id
      AND BR.book_id = B.book_id
      AND BR.borrow_date = S.borrow_date
);
GO

/*==============================================================
  4. BASIC SQL QUERIES
==============================================================*/

-- 4.1 Display all records from each table.
SELECT * FROM dbo.Genres;
SELECT * FROM dbo.Writers;
SELECT * FROM dbo.Readers;
SELECT * FROM dbo.Publishers;
SELECT * FROM dbo.LibraryBooks;
SELECT * FROM dbo.BookWriters;
SELECT * FROM dbo.BorrowingRecords;
GO

-- 4.2 Find a book by its title.
SELECT *
FROM dbo.LibraryBooks
WHERE title = N'بوف کور';
GO

-- 4.3 Display books in alphabetical order by title.
SELECT *
FROM dbo.LibraryBooks
ORDER BY title ASC;
GO

-- 4.4 Display the different genre IDs used by books.
SELECT DISTINCT genre_id
FROM dbo.LibraryBooks;
GO

-- 4.5 Count all books in the library.
SELECT COUNT(*) AS TotalBooks
FROM dbo.LibraryBooks;
GO

/*==============================================================
  5. ADVANCED SQL QUERIES
==============================================================*/

-- 5.1 Display each book with its writer and genre.
SELECT
    B.title AS BookTitle,
    W.first_name + N' ' + W.last_name AS WriterName,
    G.genre_name AS Genre
FROM dbo.LibraryBooks AS B
INNER JOIN dbo.BookWriters AS BW ON B.book_id = BW.book_id
INNER JOIN dbo.Writers AS W ON BW.writer_id = W.writer_id
LEFT JOIN dbo.Genres AS G ON B.genre_id = G.genre_id;
GO

-- 5.2 Display each book with its publisher and publication year.
SELECT
    B.title AS BookTitle,
    P.publisher_name AS PublisherName,
    B.publication_year AS PublicationYear
FROM dbo.LibraryBooks AS B
LEFT JOIN dbo.Publishers AS P ON B.publisher_id = P.publisher_id;
GO

-- 5.3 Count the number of books in each genre, including genres with zero books.
SELECT
    G.genre_name AS Genre,
    COUNT(B.book_id) AS TotalBooks
FROM dbo.Genres AS G
LEFT JOIN dbo.LibraryBooks AS B ON G.genre_id = B.genre_id
GROUP BY G.genre_name;
GO

-- 5.4 Display borrowing records with reader and book names.
SELECT
    R.full_name AS ReaderName,
    B.title AS BookTitle,
    BR.borrow_date AS BorrowDate,
    BR.due_date AS DueDate,
    BR.return_date AS ReturnDate
FROM dbo.BorrowingRecords AS BR
INNER JOIN dbo.Readers AS R ON BR.reader_id = R.reader_id
INNER JOIN dbo.LibraryBooks AS B ON BR.book_id = B.book_id;
GO

-- 5.5 Find books that have not yet been returned.
SELECT
    B.title AS BookTitle,
    R.full_name AS ReaderName,
    BR.borrow_date AS BorrowDate,
    BR.due_date AS DueDate
FROM dbo.BorrowingRecords AS BR
INNER JOIN dbo.LibraryBooks AS B ON BR.book_id = B.book_id
INNER JOIN dbo.Readers AS R ON BR.reader_id = R.reader_id
WHERE BR.return_date IS NULL;
GO

/*==============================================================
  6. UPDATE AND DELETE EXAMPLES
  These statements are intentionally comments. Remove the leading
  double hyphens only when you really want to make the change.
==============================================================*/

-- 6.1 Example UPDATE: change the phone number of reader ID 1.
-- UPDATE dbo.Readers
-- SET phone = '09120000000'
-- WHERE reader_id = 1;

-- Check the updated reader:
-- SELECT * FROM dbo.Readers WHERE reader_id = 1;

-- 6.2 Example UPDATE: change the publication year of book ID 7.
-- UPDATE dbo.LibraryBooks
-- SET publication_year = 1941
-- WHERE book_id = 7;

-- 6.3 Example DELETE: first inspect borrowing record ID 5.
-- SELECT * FROM dbo.BorrowingRecords WHERE record_id = 5;

-- Delete only that borrowing record if you are sure:
-- DELETE FROM dbo.BorrowingRecords
-- WHERE record_id = 5;
GO

/*==============================================================
  7. FINAL TESTING AND VERIFICATION
==============================================================*/

-- 7.1 List all user tables in this database.
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

-- 7.2 Count the rows in each project table.
SELECT N'Genres' AS TableName, COUNT(*) AS TotalRows FROM dbo.Genres
UNION ALL
SELECT N'Writers', COUNT(*) FROM dbo.Writers
UNION ALL
SELECT N'Readers', COUNT(*) FROM dbo.Readers
UNION ALL
SELECT N'Publishers', COUNT(*) FROM dbo.Publishers
UNION ALL
SELECT N'LibraryBooks', COUNT(*) FROM dbo.LibraryBooks
UNION ALL
SELECT N'BookWriters', COUNT(*) FROM dbo.BookWriters
UNION ALL
SELECT N'BorrowingRecords', COUNT(*) FROM dbo.BorrowingRecords;
GO

-- 7.3 Verify the book-to-writer relationships.
SELECT
    B.title AS BookTitle,
    W.first_name + N' ' + W.last_name AS WriterName
FROM dbo.LibraryBooks AS B
INNER JOIN dbo.BookWriters AS BW ON B.book_id = BW.book_id
INNER JOIN dbo.Writers AS W ON BW.writer_id = W.writer_id
ORDER BY B.book_id;
GO

/* End of Library Management System project script. */
