-- ==========================================
-- 1. DATABASE OPERATIONS
-- ==========================================

-- Create a Database
CREATE DATABASE bamazon;

-- Drop Database (Cannot be connected to it)
DROP DATABASE IF EXISTS test;

-- ==========================================
-- 2. TABLE STRUCTURE (DDL)
-- ==========================================

-- Create Table with specific Columns
CREATE TABLE products (
    product_id PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2),
    stock_quantity INTEGER DEFAULT 0,
    created_at DATE DEFAULT CURRENT_DATE
);

-- Add new Column to the Table
ALTER TABLE products ADD COLUMN category VARCHAR(255);

-- Rename a specific column
ALTER TABLE products RENAME COLUMN product_name TO name;

-- Change the data type of a column
ALTER TABLE products ALTER COLUMN price TYPE DECIMAL(12, 2);

-- Rename the entire table
ALTER TABLE products RENAME TO products_temp;
ALTER TABLE products_temp RENAME TO products;

-- =-- Remove Column from the table
ALTER TABLE products DROP COLUMN IF EXISTS category;

-- Re-adding category for the following INSERT examples
ALTER TABLE products ADD COLUMN category VARCHAR(255);

-- ==========================================
-- 3. DATA MANIPULATION (DML)
-- ==========================================

-- Load Data into a Table (Single Row)
INSERT INTO products (name, description, price, stock_quantity, created_at, category)
VALUES ('Pixel 10', '16GB RAM, 512GB Storage', 60000.00, 50, '2023-10-26', 'Phones');

-- Load Multiple rows into a table
INSERT INTO products (name, description, price, stock_quantity, created_at, category)
VALUES 
('Pixel 9A', '12GB RAM, 256GB Storage', 45000.00, 75, '2023-10-27', 'Phones'),
('Pixel Buds', 'Noise Cancelling', 15000.00, 100, '2023-10-28', 'Accessories');

-- Update data by exact match
UPDATE products 
SET price = 10000 
WHERE name = 'Pixel 10';

-- Update products using a wildcard (%)
UPDATE products 
SET price = 1000 
WHERE name LIKE 'Pixel%';

-- ==========================================
-- 4. BASIC QUERIES (SELECT)
-- ==========================================

-- Basic Data Retrieval (All columns)
SELECT * FROM products;

-- Column Projection (Specific columns)
SELECT name, price FROM products;

-- Row Filtering (WHERE clause)
SELECT * FROM products WHERE price > 4000;

-- Column Aliasing (Display name)
SELECT name AS display_name FROM products;

-- Table Aliasing
SELECT p.name FROM products AS p;

-- Date Filtering (EXTRACT method)
SELECT name FROM products WHERE EXTRACT(YEAR FROM created_at) = 2023;

-- ==========================================
-- 5. SORTING & LIMITING
-- ==========================================

-- Limit Results
SELECT * FROM products LIMIT 5;

-- Sort Low to High
SELECT * FROM products ORDER BY price ASC;

-- Sort High to Low
SELECT * FROM products ORDER BY price DESC;

-- ==========================================
-- 6. AGGREGATION & GROUPING
-- ==========================================

-- Basic Aggregates
SELECT COUNT(*), AVG(price), MAX(price) FROM products;

-- Grouping by Category
SELECT category, COUNT(*) FROM products GROUP BY category;

-- Filtering Groups (HAVING)
SELECT category, AVG(price) 
FROM products 
GROUP BY category 
HAVING AVG(price) > 5000;

-- ==========================================
-- 7. DELETION & CLEANUP
-- ==========================================

-- Delete specific rows
DELETE FROM products WHERE stock_quantity = 0;

-- Truncate Table (Fast, resets IDs, keeps structure)
TRUNCATE TABLE products RESTART IDENTITY;

-- Drop Table (Permanent deletion)
DROP TABLE IF EXISTS products;
