# SQL Constraints, Identity Columns & Database Design

> **Video Lesson:** [Stop Corrupting Your Data: Master SQL Constraints](https://www.youtube.com/watch?v=GIybgVK5eBs) (34:56)
> **Companion SQL Script:** [`a1_constraints_and_identity.sql`](./a1_constraints_and_identity.sql)

SQL **constraints** are rules enforced directly by the database engine to prevent corrupt, missing, duplicate, or orphaned data from ever entering your tables — even if an application bug tries to insert bad records.

---

## Table of Contents

1. [Constraints Overview](#1-constraints-overview)
2. [`PRIMARY KEY` (Single, Named & Composite)](#2-primary-key-single-named--composite)
3. [`NOT NULL`](#3-not-null)
4. [`UNIQUE`](#4-unique)
5. [`CHECK`](#5-check)
6. [`DEFAULT`](#6-default)
7. [`FOREIGN KEY` & `ON DELETE` Actions](#7-foreign-key--on-delete-actions)
8. [Adding & Dropping Constraints via `ALTER TABLE`](#8-adding--dropping-constraints-via-alter-table)
9. [Identity Columns (`GENERATED ALWAYS` vs. `BY DEFAULT` vs. `SERIAL`)](#9-identity-columns-generated-always-vs-by-default-vs-serial)
10. [Impact of `DELETE` vs. `TRUNCATE` on Identity Columns *(Important Postgres Correction!)*](#10-impact-of-delete-vs-truncate-on-identity-columns)
11. [Database Normalization Intuition (1NF → 2NF → 3NF)](#11-database-normalization-intuition-1nf--2nf--3nf)

---

## 1. Constraints Overview

| Constraint | Rule Enforced | Allows `NULL`? | Common Use Case |
| --- | --- | :---: | --- |
| `PRIMARY KEY` | Unique **and** not null (max 1 per table) | **No** | `product_id`, `customer_id`, `order_id` |
| `FOREIGN KEY` | Value must exist in referenced parent table's PK/Unique column | Yes *(unless `NOT NULL`)* | `products.category_id → categories.category_id` |
| `NOT NULL` | Column cannot be empty / `NULL` | **No** | `product_name`, `email`, `price` |
| `UNIQUE` | No duplicate non-null values | Yes *(multiple `NULL`s allowed by default)* | `email`, `category_name`, `(order_id, product_id)` |
| `CHECK` | Boolean condition must evaluate to `TRUE` (or `UNKNOWN`) | Yes *(unless `NOT NULL`)* | `price > 0`, `rating BETWEEN 1 AND 5` |
| `DEFAULT` | Auto-fills value when omitted from `INSERT` | N/A | `created_at DATE DEFAULT CURRENT_DATE` |

---

## 2. `PRIMARY KEY` (Single, Named & Composite)

A primary key uniquely identifies each row (`UNIQUE` + `NOT NULL`).

```sql
CREATE TABLE products (
    product_id     INTEGER PRIMARY KEY,
    product_name   VARCHAR(255) NOT NULL,
    description    VARCHAR(1000),
    price          NUMERIC(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    created_at     DATE,
    category       VARCHAR(50)
);
```

Attempting to insert two rows with `product_id = 1` fails with:
`ERROR: duplicate key value violates unique constraint "products_pkey"`.

### Explicitly Naming Constraints (Best Practice)
Naming constraints makes error logs and future `ALTER TABLE ... DROP CONSTRAINT` statements crystal clear:

```sql
CREATE TABLE products (
    product_id   INTEGER,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2),
    CONSTRAINT pk_products PRIMARY KEY (product_id)
);
```

### Composite Primary Keys
When a *combination* of columns uniquely identifies a row (common in junction/mapping tables like `enrollments(student_id, course_id)`):

```sql
CREATE TABLE order_line_flags (
    order_id   INTEGER,
    product_id INTEGER,
    is_gift    BOOLEAN DEFAULT FALSE,
    CONSTRAINT pk_order_line_flags PRIMARY KEY (order_id, product_id)
);
```

---

## 3. `NOT NULL`

Prevents missing values in mandatory columns:

```sql
product_name VARCHAR(255) NOT NULL
```

Trying to insert `NULL` fails with `ERROR: null value in column "product_name" violates not-null constraint`.

---

## 4. `UNIQUE`

Prevents duplicates while still allowing `NULL` values (in PostgreSQL, `NULL <> NULL`, so multiple `NULL`s are permitted unless you add `UNIQUE NULLS NOT DISTINCT` on PostgreSQL 15+):

```sql
email VARCHAR(255) NOT NULL UNIQUE
```

Multi-column unique constraint (e.g., prevent adding the same product twice as separate lines on the same order):

```sql
CONSTRAINT uq_order_product UNIQUE (order_id, product_id)
```

---

## 5. `CHECK`

Enforces custom business rules directly inside the database:

```sql
price          NUMERIC(10, 2) NOT NULL CHECK (price > 0),
stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
status         VARCHAR(20) CHECK (status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
CHECK (shipped_date IS NULL OR shipped_date >= order_date)
```

---

## 6. `DEFAULT`

Automatically populates a column when omitted from an `INSERT`:

```sql
created_at DATE NOT NULL DEFAULT CURRENT_DATE,
is_active  BOOLEAN NOT NULL DEFAULT TRUE
```

---

## 7. `FOREIGN KEY` & `ON DELETE` Actions

A **Foreign Key** enforces **referential integrity** between a child table and a parent table:

```sql
CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    category_id  INTEGER NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT
);
```

Inserting a product with `category_id = 99` (when only `1, 2, 3` exist in `categories`) is rejected immediately with `violates foreign key constraint`.

### What Happens When a Parent Row Is Deleted?

| Action | Behavior When Parent Is Deleted | Best For |
| --- | --- | --- |
| `ON DELETE RESTRICT` / `NO ACTION` *(default)* | **Blocks** deletion if child rows exist | `categories → products`, `customers → orders` |
| `ON DELETE CASCADE` | **Automatically deletes** matching child rows | `orders → order_items` |
| `ON DELETE SET NULL` | Sets child FK column to `NULL` | `employees (manager_id)` when a manager leaves |

---

## 8. Adding & Dropping Constraints via `ALTER TABLE`

```sql
-- Add a named constraint to an existing table
ALTER TABLE products
ADD CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0);

-- Drop a constraint by name
ALTER TABLE products
DROP CONSTRAINT IF EXISTS chk_stock_non_negative;
```

---

## 9. Identity Columns (`GENERATED ALWAYS` vs. `BY DEFAULT` vs. `SERIAL`)

Manually tracking unique IDs is error-prone. PostgreSQL supports three auto-increment patterns:

| Syntax | Standard SQL? | Allows Manual ID in `INSERT`? | Recommendation |
| --- | :---: | :---: | --- |
| `INTEGER GENERATED ALWAYS AS IDENTITY` | **Yes** | Only with `OVERRIDING SYSTEM VALUE` | **Best for strict auto-IDs** |
| `INTEGER GENERATED BY DEFAULT AS IDENTITY` | **Yes** | Yes (auto-generates if omitted) | **Best when seeding fixed IDs** *(used in `novamart`)* |
| `SERIAL` | Postgres legacy | Yes | Older style; prefer `IDENTITY` for new tables |

```sql
CREATE TABLE products (
    product_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2) NOT NULL
);

INSERT INTO products (product_name, price)
VALUES ('iPhone 15', 999.00), ('MacBook Pro', 1999.00), ('AirPods Pro', 249.00);
-- Automatically assigns product_id = 1, 2, 3!
```

---

## 10. Impact of `DELETE` vs. `TRUNCATE` on Identity Columns

> **Important PostgreSQL Correction:** Unlike MySQL (where `TRUNCATE TABLE` resets `AUTO_INCREMENT` automatically), **PostgreSQL's plain `TRUNCATE TABLE products;` defaults to `CONTINUE IDENTITY` — it does NOT reset the sequence unless you explicitly add `RESTART IDENTITY`!**

| Command | Next Inserted `product_id` (after inserting 1, 2, 3) |
| --- | :---: |
| `DELETE FROM products WHERE product_id = 2;` | **`4`** *(never reuses deleted IDs)* |
| `DELETE FROM products;` | **`4`** *(sequence is NOT reset)* |
| `TRUNCATE TABLE products;` | **`4`** *(`CONTINUE IDENTITY` is PostgreSQL's default!)* |
| `TRUNCATE TABLE products RESTART IDENTITY;` | **`1`** *(explicitly resets sequence back to 1!)* |

Run [`a1_constraints_and_identity.sql`](./a1_constraints_and_identity.sql) to see live PostgreSQL proof of all four cases!

---

## 11. Database Normalization Intuition (1NF → 2NF → 3NF)

Why did we split one giant spreadsheet into `categories`, `products`, `customers`, `orders`, and `order_items`?

- **1NF (First Normal Form):** Every cell holds a single **atomic** value (no comma-separated lists like `'iPhone, AirPods'` in one column) and every table has a primary key.
- **2NF (Second Normal Form):** In 1NF, and every non-key column depends on the **entire** primary key (in `order_items(order_id, product_id)`, `product_name` depends only on `product_id`, so it moves to `products`).
- **3NF (Third Normal Form):** In 2NF, and no **transitive** dependencies between non-key columns (e.g., `category_is_active` depends on `category_id`, not on `product_id`, so it lives in `categories`).

**Payoff:** Renaming a category updates **1 row** in `categories` instead of 10,000 rows in `products` — zero update anomalies!

---

**Next Up:** [`b_joins_readme.md`](./b_joins_readme.md) — combining normalized tables with SQL Joins & Set Operations!
