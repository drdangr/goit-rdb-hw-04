-- =====================================================================
-- Домашнє завдання до Теми 4.
-- DML та DDL команди. Складні SQL вирази
-- Репозиторій: goit-rdb-hw-04
-- =====================================================================


-- =====================================================================
-- ЗАВДАННЯ 1. DDL — створення схеми LibraryManagement та таблиць
-- =====================================================================

DROP SCHEMA IF EXISTS LibraryManagement;
CREATE SCHEMA LibraryManagement DEFAULT CHARACTER SET utf8mb4;
USE LibraryManagement;

-- ---------- authors ----------
CREATE TABLE authors (
    author_id   INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(255) NOT NULL
);

-- ---------- genres ----------
CREATE TABLE genres (
    genre_id   INT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(100) NOT NULL
);

-- ---------- books ----------
CREATE TABLE books (
    book_id          INT AUTO_INCREMENT PRIMARY KEY,
    title            VARCHAR(255) NOT NULL,
    publication_year YEAR,
    author_id        INT,
    genre_id         INT,
    CONSTRAINT fk_books_author FOREIGN KEY (author_id) REFERENCES authors (author_id),
    CONSTRAINT fk_books_genre  FOREIGN KEY (genre_id)  REFERENCES genres  (genre_id)
);

-- ---------- users ----------
CREATE TABLE users (
    user_id  INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    email    VARCHAR(255) NOT NULL
);

-- ---------- borrowed_books ----------
CREATE TABLE borrowed_books (
    borrow_id   INT AUTO_INCREMENT PRIMARY KEY,
    book_id     INT,
    user_id     INT,
    borrow_date DATE,
    return_date DATE,
    CONSTRAINT fk_borrow_book FOREIGN KEY (book_id) REFERENCES books (book_id),
    CONSTRAINT fk_borrow_user FOREIGN KEY (user_id) REFERENCES users (user_id)
);


-- =====================================================================
-- ЗАВДАННЯ 2. DML — наповнення таблиць тестовими даними
-- =====================================================================

INSERT INTO authors (author_name) VALUES
    ('George Orwell'),
    ('Harper Lee');

INSERT INTO genres (genre_name) VALUES
    ('Dystopia'),
    ('Classic');

INSERT INTO books (title, publication_year, author_id, genre_id) VALUES
    ('1984',                 1949, 1, 1),
    ('To Kill a Mockingbird',1960, 2, 2);

INSERT INTO users (username, email) VALUES
    ('dan',   'dan@example.com'),
    ('alice', 'alice@example.com');

INSERT INTO borrowed_books (book_id, user_id, borrow_date, return_date) VALUES
    (1, 1, '2026-04-01', '2026-04-15'),
    (2, 2, '2026-04-03', NULL);

-- Перевірка
SELECT * FROM authors;
SELECT * FROM genres;
SELECT * FROM books;
SELECT * FROM users;
SELECT * FROM borrowed_books;


-- =====================================================================
-- ЗАВДАННЯ 3. INNER JOIN усіх 8 таблиць БД з теми 3
-- =====================================================================

USE my_db;

SELECT *
FROM order_details od
INNER JOIN orders     o   ON od.order_id    = o.id
INNER JOIN customers  c   ON o.customer_id  = c.id
INNER JOIN products   p   ON od.product_id  = p.id
INNER JOIN categories cat ON p.category_id  = cat.id
INNER JOIN employees  e   ON o.employee_id  = e.employee_id
INNER JOIN shippers   sh  ON o.shipper_id   = sh.id
INNER JOIN suppliers  s   ON p.supplier_id  = s.id;


-- =====================================================================
-- ЗАВДАННЯ 4. Складні запити
-- =====================================================================

-- 4.1. Кількість рядків у запиті із завдання 3 (через COUNT)
SELECT COUNT(*) AS rows_count
FROM order_details od
INNER JOIN orders     o   ON od.order_id    = o.id
INNER JOIN customers  c   ON o.customer_id  = c.id
INNER JOIN products   p   ON od.product_id  = p.id
INNER JOIN categories cat ON p.category_id  = cat.id
INNER JOIN employees  e   ON o.employee_id  = e.employee_id
INNER JOIN shippers   sh  ON o.shipper_id   = sh.id
INNER JOIN suppliers  s   ON p.supplier_id  = s.id;


-- 4.2. Заміна декількох INNER JOIN на LEFT / RIGHT JOIN.
--      Відповідь — у файлі answers.md.
SELECT COUNT(*) AS rows_count_left_right
FROM order_details od
LEFT  JOIN orders     o   ON od.order_id    = o.id
LEFT  JOIN customers  c   ON o.customer_id  = c.id
LEFT  JOIN products   p   ON od.product_id  = p.id
LEFT  JOIN categories cat ON p.category_id  = cat.id
RIGHT JOIN employees  e   ON o.employee_id  = e.employee_id
RIGHT JOIN shippers   sh  ON o.shipper_id   = sh.id
INNER JOIN suppliers  s   ON p.supplier_id  = s.id;


-- 4.3. Обираємо тільки рядки, де employee_id > 3 та <= 10
SELECT *
FROM order_details od
INNER JOIN orders     o   ON od.order_id    = o.id
INNER JOIN customers  c   ON o.customer_id  = c.id
INNER JOIN products   p   ON od.product_id  = p.id
INNER JOIN categories cat ON p.category_id  = cat.id
INNER JOIN employees  e   ON o.employee_id  = e.employee_id
INNER JOIN shippers   sh  ON o.shipper_id   = sh.id
INNER JOIN suppliers  s   ON p.supplier_id  = s.id
WHERE o.employee_id > 3 AND o.employee_id <= 10;


-- 4.4. Групуємо за іменем категорії, рахуємо кількість рядків
--      і середню кількість товару (order_details.quantity)
SELECT
    cat.name                    AS category_name,
    COUNT(*)                    AS rows_in_group,
    AVG(od.quantity)            AS avg_quantity
FROM order_details od
INNER JOIN orders     o   ON od.order_id    = o.id
INNER JOIN customers  c   ON o.customer_id  = c.id
INNER JOIN products   p   ON od.product_id  = p.id
INNER JOIN categories cat ON p.category_id  = cat.id
INNER JOIN employees  e   ON o.employee_id  = e.employee_id
INNER JOIN shippers   sh  ON o.shipper_id   = sh.id
INNER JOIN suppliers  s   ON p.supplier_id  = s.id
WHERE o.employee_id > 3 AND o.employee_id <= 10
GROUP BY cat.name;


-- 4.5. Фільтруємо рядки з середньою кількістю товару > 21 (HAVING)
-- 4.6. Сортуємо за спаданням кількості рядків
-- 4.7. Виводимо 4 рядки з пропуском першого (LIMIT 4 OFFSET 1)
SELECT
    cat.name                    AS category_name,
    COUNT(*)                    AS rows_in_group,
    AVG(od.quantity)            AS avg_quantity
FROM order_details od
INNER JOIN orders     o   ON od.order_id    = o.id
INNER JOIN customers  c   ON o.customer_id  = c.id
INNER JOIN products   p   ON od.product_id  = p.id
INNER JOIN categories cat ON p.category_id  = cat.id
INNER JOIN employees  e   ON o.employee_id  = e.employee_id
INNER JOIN shippers   sh  ON o.shipper_id   = sh.id
INNER JOIN suppliers  s   ON p.supplier_id  = s.id
WHERE o.employee_id > 3 AND o.employee_id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21
ORDER BY rows_in_group DESC
LIMIT 4 OFFSET 1;
