-- =============================================================================
-- Module 07: SQL Constraints & Identity Columns (PostgreSQL 16 Verified)
-- Video: https://www.youtube.com/watch?v=GIybgVK5eBs
-- Runs inside an isolated `constraints_lab` schema so `public` stays untouched!
-- =============================================================================

DROP SCHEMA IF EXISTS constraints_lab CASCADE;
CREATE SCHEMA constraints_lab;
SET search_path TO constraints_lab;

-- -----------------------------------------------------------------------------
-- 1. PRIMARY KEY (Single Column)
-- -----------------------------------------------------------------------------
CREATE TABLE products (
    product_id     INTEGER PRIMARY KEY,
    product_name   VARCHAR(255),
    description    VARCHAR(1000),
    price          NUMERIC(10, 2),
    stock_quantity INTEGER,
    created_at     DATE,
    category       VARCHAR(50)
);

INSERT INTO products (product_id, product_name, description, price, stock_quantity, created_at, category)
VALUES
    (1, 'iPhone 15',   'Latest iPhone',     999.00, 100, TO_DATE('22-08-2023', 'DD-MM-YYYY'), 'Electronics'),
    (2, 'MacBook Pro', 'Powerful laptop',  1999.00,  50, TO_DATE('10-02-2021', 'DD-MM-YYYY'), 'Computers'),
    (3, 'AirPods Pro', 'Wireless earbuds',  249.00, 200, TO_DATE('15-04-2022', 'DD-MM-YYYY'), 'Audio');

-- Uncomment to test PRIMARY KEY violation (duplicate product_id = 1):
-- INSERT INTO products (product_id, product_name, price) VALUES (1, 'Duplicate Item', 50.00);
-- ERROR: duplicate key value violates unique constraint "products_pkey"

-- -----------------------------------------------------------------------------
-- 2. NAMED & COMPOSITE PRIMARY KEYS
-- -----------------------------------------------------------------------------
DROP TABLE products;

CREATE TABLE products (
    product_id   INTEGER,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2),
    CONSTRAINT pk_products PRIMARY KEY (product_id)
);

CREATE TABLE order_line_notes (
    order_id   INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    gift_note  VARCHAR(255),
    CONSTRAINT pk_order_line_notes PRIMARY KEY (order_id, product_id)
);

-- Same order_id with different product_id -> SUCCEEDS
INSERT INTO order_line_notes VALUES (1001, 1, 'Happy Birthday!'), (1001, 2, NULL);
-- Same (order_id, product_id) pair -> FAILS:
-- INSERT INTO order_line_notes VALUES (1001, 1, 'Another note');

-- -----------------------------------------------------------------------------
-- 3. NOT NULL, UNIQUE, CHECK & DEFAULT COMBINED
-- -----------------------------------------------------------------------------
DROP TABLE products;

CREATE TABLE products (
    product_id     INTEGER PRIMARY KEY,
    product_name   VARCHAR(255) NOT NULL UNIQUE,
    description    VARCHAR(1000),
    price          NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    created_at     DATE NOT NULL DEFAULT CURRENT_DATE,
    category       VARCHAR(50) NOT NULL DEFAULT 'General'
);

-- Notice created_at, stock_quantity, and category automatically use DEFAULT values!
INSERT INTO products (product_id, product_name, description, price)
VALUES
    (1, 'iPhone 15',   'Latest iPhone',    999.00),
    (2, 'MacBook Pro', 'Powerful laptop', 1999.00);

SELECT * FROM products;

-- Uncomment any line below to see PostgreSQL reject bad data:
-- INSERT INTO products (product_id, product_name, price) VALUES (3, NULL, 100.00);        -- NOT NULL fails
-- INSERT INTO products (product_id, product_name, price) VALUES (3, 'iPhone 15', 100.00); -- UNIQUE fails
-- INSERT INTO products (product_id, product_name, price) VALUES (3, 'AirPods', -10.00);   -- CHECK (price > 0) fails

-- Adding & dropping a constraint on an existing table with ALTER TABLE
ALTER TABLE products ADD CONSTRAINT chk_max_price CHECK (price <= 100000);
ALTER TABLE products DROP CONSTRAINT chk_max_price;

-- -----------------------------------------------------------------------------
-- 4. FOREIGN KEY & ON DELETE ACTIONS (RESTRICT vs CASCADE vs SET NULL)
-- -----------------------------------------------------------------------------
DROP TABLE products;

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    category_id  INTEGER REFERENCES categories(category_id) ON DELETE SET NULL
);

INSERT INTO categories VALUES (1, 'Electronics'), (2, 'Books'), (3, 'Clothing');
INSERT INTO products VALUES
    (1, 'Laptop X100', 1200.00, 1),
    (2, 'Sapiens',       20.00, 2),
    (3, 'Cotton Tee',    25.00, 3);

-- Fails: category_id = 99 does not exist in parent `categories` table!
-- INSERT INTO products VALUES (4, 'Orphan Item', 50.00, 99);

-- Because ON DELETE SET NULL is configured, deleting category 3 sets product 3's category_id to NULL
DELETE FROM categories WHERE category_id = 3;
SELECT product_id, product_name, category_id FROM products ORDER BY product_id;

-- -----------------------------------------------------------------------------
-- 5. IDENTITY COLUMNS + DELETE vs TRUNCATE (CONTINUE vs RESTART IDENTITY!)
-- -----------------------------------------------------------------------------
DROP TABLE products;

CREATE TABLE products (
    product_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2) NOT NULL
);

INSERT INTO products (product_name, price) VALUES
    ('iPhone 15',   999.00),
    ('MacBook Pro', 1999.00),
    ('AirPods Pro', 249.00);
-- IDs assigned: 1, 2, 3

-- A) DELETE does NOT reset the identity sequence -> next ID is 4
DELETE FROM products WHERE product_id = 2;
INSERT INTO products (product_name, price) VALUES ('MacBook Air', 1199.00);
SELECT 'After DELETE row 2' AS step, product_id, product_name FROM products ORDER BY product_id;

-- B) Plain TRUNCATE defaults to CONTINUE IDENTITY in PostgreSQL -> next ID is 5 (NOT 1!)
TRUNCATE TABLE products;
INSERT INTO products (product_name, price) VALUES ('After plain TRUNCATE (ID=5!)', 500.00);
SELECT 'After plain TRUNCATE' AS step, product_id, product_name FROM products;

-- C) TRUNCATE ... RESTART IDENTITY resets the sequence back to 1!
TRUNCATE TABLE products RESTART IDENTITY;
INSERT INTO products (product_name, price) VALUES ('After RESTART IDENTITY (ID=1!)', 500.00);
SELECT 'After TRUNCATE RESTART IDENTITY' AS step, product_id, product_name FROM products;

-- Cleanup sandbox schema
SET search_path TO public;
DROP SCHEMA IF EXISTS constraints_lab CASCADE;
