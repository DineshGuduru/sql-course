# SQL Joins & Set Operations Explained

> **Video Lesson:** [SQL Joins Made Easy | Left | Right | Inner | Outer](https://www.youtube.com/watch?v=UqG_I8PJruc) (24:36)
> **Companion SQL Scripts:** [`b2_joins_and_set_operations.sql`](./b2_joins_and_set_operations.sql) · [`b1_create_products_and_categories_table.sql`](./b1_create_products_and_categories_table.sql)

In real-world relational databases, information is normalized into smaller, focused tables (`customers`, `orders`, `order_items`, `products`, `categories`). **SQL Joins** stitch those tables back together on shared key columns at query time.

---

## Quick Reference Matrix

| Join Type | Keeps Left Unmatched? | Keeps Right Unmatched? | Typical Use Case |
| --- | :---: | :---: | --- |
| **`INNER JOIN`** *(or `JOIN`)* | No | No | Only records that match in **both** tables |
| **`LEFT JOIN`** | **Yes** (`NULL` right) | No | Keep every primary entity + optional details |
| **`RIGHT JOIN`** | No | **Yes** (`NULL` left) | Inverse of `LEFT JOIN` *(less common; swap tables to use `LEFT JOIN`)* |
| **`FULL OUTER JOIN`** | **Yes** | **Yes** | Reconcile / audit everything across both tables |
| **`LEFT ANTI-JOIN`** | **Only unmatched** | No | Find *missing* items (`WHERE right.id IS NULL`) |
| **`CROSS JOIN`** | N/A | N/A | Every possible combination (`M × N` rows) |
| **`SELF JOIN`** | Depends | Depends | Hierarchies (e.g., employee → manager in same table) |

---

## 1. Visual Toy Sandbox (6 Products × 5 Categories)

> **Bug Fix Note:** In an earlier draft of this script, `products.category_id` had a `FOREIGN KEY` constraint while inserting unmatched `category_id = 7`, which causes PostgreSQL to reject the insert! To intentionally inspect **unmatched / orphan rows** in this teaching sandbox, we omit the FK constraint on `demo_products` below (in production, keep the FK constraint — and use `NULL` for uncategorized items). We also corrected the placeholder prices (`MacBook Pro 16` → `$2499`, `Apple AirTag` → `$29`).

```sql
CREATE TABLE demo_categories (
    category_id        INTEGER PRIMARY KEY,
    category_name      VARCHAR(50) UNIQUE NOT NULL,
    is_active_category BOOLEAN DEFAULT TRUE
);

CREATE TABLE demo_products (
    product_id   INTEGER PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price        NUMERIC(10, 2) NOT NULL,
    category_id  INTEGER -- No FK intentionally so we can demonstrate unmatched category_id = 7
);

INSERT INTO demo_categories VALUES
    (1, 'Accessories',   TRUE),
    (2, 'Laptops',       TRUE),
    (3, 'Wearables',     TRUE),
    (4, 'Mobile',        TRUE),
    (5, 'Entertainment', FALSE);  -- No matching products!

INSERT INTO demo_products VALUES
    (1, 'iPhone 15',            999.00, 4),
    (2, 'MacBook Pro 16',      2499.00, 2),
    (3, 'AirPods Pro 3rd Gen',  249.00, 1),
    (4, 'Apple Watch Series 9', 399.00, 3),
    (5, 'Apple AirTag',          29.00, 7), -- No matching category!
    (6, 'Apple HomePod',        299.00, 7); -- No matching category!
```

---

## 2. The "Big Four" Joins (Exact Verified Outputs)

### 2.1 `INNER JOIN` — Only Matching Rows (4 rows)
```sql
SELECT p.product_id, p.product_name, p.category_id AS prod_cat_id, c.category_name
FROM demo_products p
INNER JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY p.product_id;
```
| `product_id` | `product_name` | `prod_cat_id` | `category_name` |
| :---: | --- | :---: | --- |
| 1 | iPhone 15 | 4 | Mobile |
| 2 | MacBook Pro 16 | 2 | Laptops |
| 3 | AirPods Pro 3rd Gen | 1 | Accessories |
| 4 | Apple Watch Series 9 | 3 | Wearables |

*Excluded:* `Apple AirTag` & `Apple HomePod` (`category_id = 7` has no match) and `Entertainment` (`category_id = 5` has no products).

### 2.2 `LEFT JOIN` — All Products + Matching Categories (6 rows)
```sql
SELECT p.product_id, p.product_name, p.category_id AS prod_cat_id, c.category_name
FROM demo_products p
LEFT JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY p.product_id;
```
| `product_id` | `product_name` | `prod_cat_id` | `category_name` |
| :---: | --- | :---: | --- |
| 1 | iPhone 15 | 4 | Mobile |
| 2 | MacBook Pro 16 | 2 | Laptops |
| 3 | AirPods Pro 3rd Gen | 1 | Accessories |
| 4 | Apple Watch Series 9 | 3 | Wearables |
| 5 | Apple AirTag | 7 | `NULL` |
| 6 | Apple HomePod | 7 | `NULL` |

### 2.3 `RIGHT JOIN` — All Categories + Matching Products (5 rows)
```sql
SELECT p.product_id, p.product_name, c.category_id, c.category_name
FROM demo_products p
RIGHT JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY c.category_id;
```
| `product_id` | `product_name` | `category_id` | `category_name` |
| :---: | --- | :---: | --- |
| 3 | AirPods Pro 3rd Gen | 1 | Accessories |
| 2 | MacBook Pro 16 | 2 | Laptops |
| 4 | Apple Watch Series 9 | 3 | Wearables |
| 1 | iPhone 15 | 4 | Mobile |
| `NULL` | `NULL` | 5 | Entertainment |

### 2.4 `FULL OUTER JOIN` — Everything from Both Tables (7 rows)
```sql
SELECT p.product_id, p.product_name, c.category_id, c.category_name
FROM demo_products p
FULL OUTER JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY p.product_id NULLS LAST, c.category_id;
```
Returns all 4 matched rows **plus** rows 5 & 6 (`category_name = NULL`) **plus** category 5 `Entertainment` (`product_name = NULL`).

---

## 3. Classic Interview Trap: `ON` Filter vs. `WHERE` Filter on a `LEFT JOIN`!

When filtering the **right** table in a `LEFT JOIN`:
- Putting `AND c.is_active_category = TRUE` inside **`ON`** keeps all left rows (setting unmatched/inactive right columns to `NULL`).
- Putting `WHERE c.is_active_category = TRUE` drops rows where `c.is_active_category` is `NULL` — **silently turning your `LEFT JOIN` into an `INNER JOIN`!**

---

## 4. Anti-Joins (Finding Missing Data)

```sql
-- Find customers who have NEVER placed an order (novamart)
SELECT c.customer_id, c.first_name, c.last_name, c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Find categories with ZERO products
SELECT c.category_id, c.category_name
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
WHERE p.product_id IS NULL;
```

---

## 5. Multi-Table Joins (Real-World E-Commerce Chain)

```sql
SELECT
    o.order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2) AS line_total
FROM orders o
JOIN customers   c   ON o.customer_id = c.customer_id
JOIN order_items oi  ON o.order_id    = oi.order_id
JOIN products    p   ON oi.product_id = p.product_id
JOIN categories  cat ON p.category_id = cat.category_id
WHERE o.status = 'Delivered'
ORDER BY o.order_date DESC, o.order_id
LIMIT 15;
```

---

## 6. `CROSS JOIN` & `SELF JOIN`

- **`CROSS JOIN`:** Produces all `M × N` combinations (no `ON` clause). Great for generating calendar × category reporting scaffolds so months with 0 sales still show `0` instead of disappearing!
- **`SELF JOIN`:** Joins a table to itself using two distinct aliases:

```sql
-- Employee -> Manager lookup on `novamart.employees`
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.job_title,
    COALESCE(m.first_name || ' ' || m.last_name, 'Board / Top-Level') AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;
```

---

## 7. Set Operations (`UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT`)

Joins combine columns **horizontally** (side by side). Set operations stack rows **vertically** (same number of columns & compatible types):

| Operator | What It Returns | Removes Duplicates? | Speed |
| --- | --- | :---: | --- |
| `UNION ALL` | All rows from both queries | **No** | Fastest *(default choice unless dedup needed!)* |
| `UNION` | Distinct rows across both queries | Yes | Slower (sorts/hashes) |
| `INTERSECT` | Distinct rows present in **both** queries | Yes | Medium |
| `EXCEPT` | Distinct rows in query 1 **not** in query 2 | Yes | Medium |

See full working queries (e.g., comparing 2023 vs. 2024 customer lists) in [`b2_joins_and_set_operations.sql`](./b2_joins_and_set_operations.sql)!

---

**Next Up:** [`c_subqueries_readme.md`](./c_subqueries_readme.md) — Subqueries, `EXISTS`, CTEs & Recursive CTEs!
