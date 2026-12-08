# SQL for Beginners — Complete Study Guide (PostgreSQL + pgAdmin 4)

> **Companion SQL Script:** [`commands.sql`](./commands.sql) | **Next Guide:** [`02_nulls_functions_and_case_readme.md`](./02_nulls_functions_and_case_readme.md)
> **Full Database Setup:** [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql)

## Table of Contents

1. [Introduction & Course Overview](#1-introduction--course-overview)
2. [What Is SQL?](#2-what-is-sql)
3. [Why Learn SQL?](#3-why-learn-sql)
4. [What Is a Database? (Spreadsheet Analogy)](#4-what-is-a-database-spreadsheet-analogy)
5. [Install PostgreSQL & pgAdmin 4](#5-install-postgresql--pgadmin-4)
6. [The 5 Types of SQL Commands](#6-the-5-types-of-sql-commands)
7. [Create a Test Database](#7-create-a-test-database)
8. [Drop a Database](#8-drop-a-database)
9. [Create the `novamart` Database](#9-create-the-novamart-database)
10. [Creating Your First Table (`products`) & Data Types](#10-creating-your-first-table-products--data-types)
11. [Load Data (`INSERT INTO`)](#11-load-data-insert-into)
12. [Add & Modify Table Columns (`ALTER TABLE`)](#12-add--modify-table-columns-alter-table)
13. [Read & Filter Data (`SELECT`, `DISTINCT`, `WHERE`)](#13-read--filter-data-select-distinct-where)
14. [Limit & Pagination (`LIMIT` / `OFFSET`)](#14-limit--pagination-limit--offset)
15. [Sorting (`ORDER BY`)](#15-sorting-order-by)
16. [Aggregate Functions](#16-aggregate-functions)
17. [Grouping Data (`GROUP BY`)](#17-grouping-data-group-by)
18. [Filtering Groups (`HAVING` vs. `WHERE`)](#18-filtering-groups-having-vs-where)
19. [SQL Logical Order of Execution](#19-sql-logical-order-of-execution)
20. [Modify Data (`UPDATE`)](#20-modify-data-update)
21. [Remove Data (`DELETE` vs. `TRUNCATE`)](#21-remove-data-delete-vs-truncate)
22. [Remove / Drop Table (`DROP TABLE`)](#22-remove--drop-table-drop-table)

---

### 1. Introduction & Course Overview

SQL is deceptively simple to read, yet knowing how to apply it to real-world datasets is where most beginners get stuck.

Hi everyone — I'm **Dinesh**, a Data Engineer at Google. By the end of this complete course, you will be confident writing the queries needed for **90%+ of real-world data engineering, data analytics, software engineering, and interview tasks** — from creating your very first table all the way to joins, CTEs, window functions, query optimization, and an end-to-end e-commerce analytics project.

---

### 2. What Is SQL?

**SQL (Structured Query Language)** — pronounced either *"ess-cue-ell"* or *"sequel"* — is the standard language for communicating with relational databases (RDBMS).

It powers **CRUD** operations:
- **C — Create:** Add databases, tables, and rows (`CREATE`, `INSERT`)
- **R — Read:** Retrieve and analyze data (`SELECT`)
- **U — Update:** Modify existing records (`UPDATE`)
- **D — Delete:** Remove records or objects (`DELETE`, `TRUNCATE`, `DROP`)

Learn SQL once and apply it almost everywhere: **PostgreSQL, MySQL, SQL Server, Oracle, SQLite, Snowflake, BigQuery, Redshift, and Spark SQL**.

---

### 3. Why Learn SQL?

Languages like Python, Java, Go, and Rust come and go across frameworks, yet **SQL has remained essential for 50 years**:
- **Data Engineers** build transformation pipelines, data warehouses, and quality checks.
- **Data Analysts & BI Engineers** calculate KPIs, dashboards, and executive metrics.
- **Data Scientists** extract training datasets and validate experiment outcomes.
- **Software Engineers** design schemas, optimize slow API queries, and manage transactions.

---

### 4. What Is a Database? (Spreadsheet Analogy)

If you have ever used Excel or Google Sheets, you already understand relational tables:

| Spreadsheet Concept | PostgreSQL Concept | Example |
| --- | --- | --- |
| Workbook file | **Database** | `novamart` |
| Folder of tabs | **Schema** | `public` |
| Sheet tab | **Table** | `products`, `customers`, `orders` |
| Column (`A, B, C...`) | **Column / Attribute** | `product_name`, `price`, `stock_quantity` |
| Row (`1, 2, 3...`) | **Row / Record** | `(1, 'Laptop X100', ..., 1200.00, 50)` |

For a full conceptual overview (data, DBMS, SQL vs. NoSQL), see [`01_database_fundamentals/README.md`](../01_database_fundamentals/README.md) or watch [What is a Database | Types | DBMS](https://www.youtube.com/watch?v=G6Fqv_I_5ok).

---

### 5. Install PostgreSQL & pgAdmin 4

We use **PostgreSQL 16** and **pgAdmin 4** throughout this course. Choose either Docker (1 command, auto-loads `novamart`) or native installers:

- **Full Step-by-Step Guide (Docker Compose, Docker CLI, macOS, Windows):** [`setup/00_install_guide.md`](../setup/00_install_guide.md)
- **Video (Docker on Mac):** [Install PostgreSQL and pgAdmin using Docker in Mac](https://www.youtube.com/watch?v=ra3XURyg3W0)
- **Video (Native on Mac):** [Install PostgreSQL and pgAdmin in Mac](https://www.youtube.com/watch?v=UbubT-em2PI)

Quickstart with Docker Compose:
```bash
docker compose up -d
# Open http://localhost:8080 (admin@admin.com / root)
```

---

### 6. The 5 Types of SQL Commands

- **DDL (Data Definition Language):** Defines *structure* — `CREATE`, `ALTER`, `DROP`, `TRUNCATE`
- **DML (Data Manipulation Language):** Manipulates *rows* — `INSERT`, `UPDATE`, `DELETE`
- **DQL (Data Query Language):** Retrieves *data* — `SELECT`
- **DCL (Data Control Language):** Controls *access/permissions* — `GRANT`, `REVOKE`
- **TCL (Transaction Control Language):** Manages *transactions* — `BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`

---

### 7. Create a Test Database

When PostgreSQL installs, it includes a default maintenance database named `postgres`. For real applications, teams isolate separate databases (e.g., `dev`, `staging`, `prod`).

```sql
CREATE DATABASE test_db;
```

In pgAdmin 4, highlight the command, click **▶ Execute (`F5`)**, then right-click **Databases → Refresh** to see `test_db`.

---

### 8. Drop a Database

`DROP DATABASE` **permanently destroys** the database and every table/row inside it:

```sql
DROP DATABASE IF EXISTS test_db;
```

> **Common Error (`SQL state: 55006`):** `ERROR: database "test_db" is being accessed by other users`.
> PostgreSQL will not let you drop a database while any Query Tool tab is connected to it. Close tabs pointing to `test_db` (or disconnect `test_db` in Object Explorer) and run `DROP DATABASE` from `postgres`. On PostgreSQL 13+ in local dev, you can also run `DROP DATABASE IF EXISTS test_db WITH (FORCE);`.

---

### 9. Create the `novamart` Database

```sql
CREATE DATABASE novamart;
```

Refresh **Databases** in Object Explorer, then **right-click `novamart` → Query Tool**. Confirm the tab header reads `novamart/root@pgdb` before creating tables!

---

### 10. Creating Your First Table (`products`) & Data Types

Start with a minimal single-column table:

```sql
CREATE TABLE products (
    product_name TEXT
);
```

SQL ignores line breaks and whitespace — a semicolon (`;`) marks the end of a command.

#### Essential PostgreSQL Data Types

| Type | Stores | Best Practice |
| --- | --- | --- |
| `INTEGER` / `INT` | Whole numbers (`-2.1B` to `+2.1B`) | IDs, quantities, counts |
| `BIGINT` | Huge whole numbers | High-volume event/order IDs |
| `NUMERIC(p, s)` / `DECIMAL(p, s)` | Exact fixed-point decimals | **Always use for money & prices** (never `FLOAT`!) |
| `VARCHAR(n)` | Variable-length text up to `n` chars | Names, emails, SKUs, categories |
| `TEXT` | Unlimited-length text | Descriptions, reviews, notes |
| `BOOLEAN` | `TRUE`, `FALSE`, or `NULL` | Flags (`is_active`) |
| `DATE` | Calendar date (`YYYY-MM-DD`) | Birth dates, `created_at` date |
| `TIMESTAMP` / `TIMESTAMPTZ` | Date + time (with timezone) | Audit logs, event timestamps |

Drop the starter table and create the full `products` table:

```sql
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id     INTEGER PRIMARY KEY,
    product_name   VARCHAR(255) NOT NULL,
    description    VARCHAR(1000),
    price          DECIMAL(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    created_at     DATE
);
```

---

### 11. Load Data (`INSERT INTO`)

Always specify explicit column names so your insert never breaks when a column is added later:

```sql
-- Single-row insert
INSERT INTO products (product_id, product_name, description, price, stock_quantity, created_at)
VALUES (1, 'Pixel 10', '16GB RAM, 512GB Storage', 999.00, 50, '2023-10-26');

-- Multi-row bulk insert
INSERT INTO products (product_id, product_name, description, price, stock_quantity, created_at)
VALUES
    (2, 'Pixel 9A',   '12GB RAM, 256GB Storage', 499.00,  75, '2023-10-27'),
    (3, 'Pixel Buds', 'Active Noise Cancelling', 199.00, 100, '2023-10-28');
```

To load the full **100-product flat table** used in P3–P4, run [`02_sql_basics/ddl/01_create_products_table_and_insert_data.ddl`](../02_sql_basics/ddl/01_create_products_table_and_insert_data.ddl). For the complete **7-table normalized database**, run [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql).

---

### 12. Add & Modify Table Columns (`ALTER TABLE`)

Use `ALTER TABLE` to evolve a table **without dropping existing data**:

```sql
-- Add a new column
ALTER TABLE products ADD COLUMN category VARCHAR(50);

-- Rename a column
ALTER TABLE products RENAME COLUMN product_name TO name;

-- Change a column's data type (watch out for truncation/cast errors!)
ALTER TABLE products ALTER COLUMN price TYPE DECIMAL(12, 2);

-- Rename the table itself
ALTER TABLE products RENAME TO products_temp;
ALTER TABLE products_temp RENAME TO products;

-- Drop a column safely
ALTER TABLE products DROP COLUMN IF EXISTS temp_notes;
```

> **Caution:** Narrowing a type (e.g., `DECIMAL` → `INT` or `VARCHAR` containing letters → `INT`) can lose precision or fail. Always test on staging / back up before altering production tables.

---

### 13. Read & Filter Data (`SELECT`, `DISTINCT`, `WHERE`)

*(Examples below use the flat 100-row `products` table from `01_create_products_table_and_insert_data.ddl`.)*

```sql
-- All columns and rows (fine for quick exploration; avoid in production apps)
SELECT * FROM products;

-- Select specific columns (projection)
SELECT product_name, price FROM products;

-- Calculated column + column alias (AS)
SELECT
    product_name AS item_name,
    price,
    stock_quantity,
    price * stock_quantity AS inventory_value
FROM products;

-- Table alias (shortens queries & mandatory for self-joins)
SELECT p.product_name, p.price
FROM products AS p;

-- Unique values only
SELECT DISTINCT category FROM products ORDER BY category;

-- Filter rows with WHERE
SELECT product_name, price
FROM products
WHERE price > 1000;

-- Combining conditions (ALWAYS parenthesize mixed AND / OR!)
SELECT product_name, category, price
FROM products
WHERE (category = 'Laptops' OR category = 'iPhones')
  AND price >= 1000;

-- Ranges (inclusive), Lists, and Pattern Matching
SELECT product_name, price FROM products WHERE price BETWEEN 500 AND 1000;
SELECT product_name, category FROM products WHERE category IN ('Laptops', 'Monitors');
SELECT product_name FROM products WHERE product_name LIKE 'iPhone%';   -- case-sensitive
SELECT product_name FROM products WHERE product_name ILIKE '%pro%';    -- PostgreSQL case-insensitive

-- Date filtering
SELECT product_name, created_at
FROM products
WHERE EXTRACT(YEAR FROM created_at) = 2023;

SELECT product_name, created_at
FROM products
WHERE TO_CHAR(created_at, 'YYYY') = '2024';
```

> **Performance Tip:** On huge indexed tables, `WHERE created_at >= '2023-01-01' AND created_at < '2024-01-01'` lets PostgreSQL use a B-Tree index, whereas wrapping `created_at` in `EXTRACT(...)` prevents standard index usage!

---

### 14. Limit & Pagination (`LIMIT` / `OFFSET`)

```sql
-- First 5 rows
SELECT * FROM products LIMIT 5;

-- Top 10 product names and prices
SELECT product_name, price FROM products LIMIT 10;

-- Page 2 (rows 11–20) — ALWAYS pair LIMIT/OFFSET with ORDER BY for deterministic output!
SELECT product_id, product_name, price
FROM products
ORDER BY product_id
LIMIT 10 OFFSET 10;
```

---

### 15. Sorting (`ORDER BY`)

```sql
-- Lowest price to highest (ASC is the default)
SELECT product_name, price FROM products ORDER BY price ASC;

-- Highest price to lowest
SELECT product_name, price FROM products ORDER BY price DESC;

-- Multi-column sort (tie-breaker: alphabetical within identical prices)
SELECT product_name, price
FROM products
ORDER BY price DESC, product_name ASC;

-- Explicit NULL positioning (Postgres defaults: ASC -> NULLS LAST, DESC -> NULLS FIRST)
SELECT first_name, phone
FROM customers
ORDER BY phone ASC NULLS FIRST;
```

---

### 16. Aggregate Functions

Aggregate functions collapse many rows into a single summary value:

| Function | Behavior | Ignores `NULL`? |
| --- | --- | :---: |
| `COUNT(*)` | Counts **all rows** (including rows with `NULL`s) | No |
| `COUNT(col)` | Counts **non-null** values in `col` | Yes |
| `COUNT(DISTINCT col)` | Counts **unique non-null** values | Yes |
| `SUM(col)` | Total of numeric values | Yes |
| `AVG(col)` | Arithmetic mean | Yes |
| `MIN(col)` / `MAX(col)` | Smallest / largest value (works on numbers, dates, text) | Yes |

```sql
SELECT
    COUNT(*)             AS total_products,
    SUM(stock_quantity)  AS total_units,
    ROUND(AVG(price), 2) AS avg_price,
    MIN(price)           AS cheapest,
    MAX(price)           AS most_expensive
FROM products;
```

---

### 17. Grouping Data (`GROUP BY`)

```sql
SELECT
    category,
    COUNT(*)             AS product_count,
    ROUND(AVG(price), 2) AS avg_price,
    MAX(price)           AS highest_price
FROM products
GROUP BY category
ORDER BY avg_price DESC;
```

> **Golden Rule of `GROUP BY`:** Every non-aggregated column in your `SELECT` list **must** appear in `GROUP BY` (otherwise PostgreSQL raises an error because it wouldn't know which single value to show for the group).

---

### 18. Filtering Groups (`HAVING` vs. `WHERE`)

- **`WHERE`** filters **individual rows *before*** `GROUP BY` (cannot contain `COUNT`, `AVG`, `SUM`).
- **`HAVING`** filters **aggregated groups *after*** `GROUP BY`.

```sql
-- Find categories whose average price (for items with stock > 10) exceeds $800
SELECT
    category,
    COUNT(*)             AS num_products,
    ROUND(AVG(price), 2) AS avg_price
FROM products
WHERE stock_quantity > 10
GROUP BY category
HAVING AVG(price) > 800
ORDER BY avg_price DESC;
```

---

### 19. SQL Logical Order of Execution

You **write** a query starting with `SELECT`, yet PostgreSQL **logically evaluates** it in this exact order:

```
  1. FROM / JOIN       → Locate tables and combine rows
  2. WHERE             → Drop individual rows that fail the condition
  3. GROUP BY          → Bucket surviving rows into groups
  4. HAVING            → Drop groups that fail aggregate conditions
  5. SELECT            → Compute expressions, window functions & column aliases
  6. DISTINCT          → Remove duplicate output rows
  7. ORDER BY          → Sort the final rows (aliases from SELECT ARE visible here!)
  8. LIMIT / OFFSET    → Slice the requested page of rows
```

**Why this explains the #1 SQL beginner error:**
```sql
-- FAILS: `inventory_value` does not exist yet when step 2 (WHERE) runs!
SELECT product_name, price * stock_quantity AS inventory_value
FROM products
WHERE inventory_value > 50000;

-- WORKS: Repeat expression in WHERE (or wrap in a CTE/subquery), alias works in ORDER BY!
SELECT product_name, price * stock_quantity AS inventory_value
FROM products
WHERE price * stock_quantity > 50000
ORDER BY inventory_value DESC;
```

---

### 20. Modify Data (`UPDATE`)

> **Safety Rule:** Always run a `SELECT` with your exact `WHERE` clause **first**. Forgetting `WHERE` in an `UPDATE` modifies **every single row** in the table!

```sql
-- Step 1: Preview the exact row(s) you're about to change
SELECT product_id, product_name, price
FROM products
WHERE product_name = 'iPhone 14 Pro';

-- Step 2: Update by exact match (or even safer, by primary key product_id!)
UPDATE products
SET price = 1149.00
WHERE product_id = 16;

-- Pattern-based update (e.g., apply a 10% discount to all iPhones)
UPDATE products
SET price = ROUND(price * 0.90, 2)
WHERE product_name LIKE 'iPhone%';
```

---

### 21. Remove Data (`DELETE` vs. `TRUNCATE`)

```sql
-- Remove specific rows (always preview with SELECT first!)
DELETE FROM products
WHERE stock_quantity = 0;

-- Remove ALL rows (keeps table structure; does NOT reset identity sequence)
DELETE FROM products;

-- Fast table wipe (DDL — keeps structure)
TRUNCATE TABLE products;

-- Fast table wipe AND reset identity/SERIAL counter back to 1
TRUNCATE TABLE products RESTART IDENTITY;
```

| Dimension | `DELETE` | `TRUNCATE` | `DROP TABLE` |
| --- | --- | --- | --- |
| **SQL Category** | DML | DDL | DDL |
| **Supports `WHERE`?** | Yes | No (all rows) | No (entire table) |
| **Table Structure Kept?** | Yes | Yes | **No (deleted!)** |
| **Resets Identity Sequence?** | No | Only with `RESTART IDENTITY` *(PostgreSQL default is `CONTINUE IDENTITY`)* | N/A (sequence removed) |
| **Can Roll Back in Postgres?** | Yes | **Yes** *(PostgreSQL supports transactional DDL!)* | **Yes** *(inside `BEGIN...ROLLBACK`)* |
| **Speed on Millions of Rows** | Slower (logs every row) | Very fast (deallocates storage pages) | Instant |

---

### 22. Remove / Drop Table (`DROP TABLE`)

```sql
-- Permanently removes both data AND table definition
DROP TABLE products;

-- Safe version: does nothing instead of raising an error if missing
DROP TABLE IF EXISTS products;
```

---

**Next Up:** [`02_nulls_functions_and_case_readme.md`](./02_nulls_functions_and_case_readme.md) — mastering `NULL` logic, string/math/date functions, and `CASE WHEN`!
