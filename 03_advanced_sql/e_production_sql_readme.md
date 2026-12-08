# Production SQL — Views, Indexes, Optimization, Transactions, DCL & Modern Postgres

> **Companion SQL Script:** [`e1_production_sql.sql`](./e1_production_sql.sql)
> **Requires:** [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql)

Knowing `SELECT` and Window Functions helps you *write* queries. This module teaches you how **real production databases** stay fast, safe, reusable, and secure.

---

## 1. Views & Materialized Views

| Feature | Standard `VIEW` | `MATERIALIZED VIEW` |
| --- | --- | --- |
| **Stores data on disk?** | **No** (saved virtual query) | **Yes** (physically cached snapshot) |
| **Freshness** | Always 100% live | Snapshot as of last `REFRESH` |
| **Read speed on heavy joins** | Re-runs query every time | Near-instant |
| **Supports Indexes?** | No | **Yes** (including `REFRESH ... CONCURRENTLY` with a `UNIQUE` index!) |
| **Best For** | Hiding complex joins, exposing safe columns to BI tools | Heavy executive dashboards, monthly rollups |

```sql
-- Standard View
CREATE OR REPLACE VIEW v_order_details AS
SELECT o.order_id, o.order_date, o.status,
       c.first_name || ' ' || c.last_name AS customer_name,
       cat.category_name, p.product_name, oi.quantity, oi.unit_price
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id;

-- Materialized View
CREATE MATERIALIZED VIEW mv_monthly_category_revenue AS
SELECT DATE_TRUNC('month', o.order_date)::DATE AS sales_month,
       cat.category_name,
       SUM(ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2)) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
WHERE o.status <> 'Cancelled'
GROUP BY 1, 2;

REFRESH MATERIALIZED VIEW mv_monthly_category_revenue;
```

---

## 2. Indexes & Reading `EXPLAIN ANALYZE`

An **index** (default **B-Tree** in PostgreSQL) is like the index at the back of a textbook — instead of flipping through every single page (**`Seq Scan`**), PostgreSQL jumps straight to the matching rows (**`Index Scan`** / **`Bitmap Index Scan`**).

### Index Types to Know
- **Single-column B-Tree:** `CREATE INDEX idx_orders_customer ON orders(customer_id);` *(Note: PostgreSQL auto-indexes `PRIMARY KEY` and `UNIQUE`, **NOT** `FOREIGN KEY` columns!)*
- **Composite B-Tree:** `CREATE INDEX idx_orders_status_date ON orders(status, order_date DESC);` — remember the **leftmost prefix rule** (helps queries filtering `status` alone or `status + order_date`, not `order_date` alone).
- **Partial Index:** `CREATE INDEX idx_orders_active ON orders(order_date) WHERE status IN ('Pending', 'Processing');` — tiny, ultra-fast!
- **GIN Index:** Used for **`JSONB`**, arrays, and full-text search.

> **Trade-off:** Indexes speed up **`SELECT`**, **`JOIN`**, and **`ORDER BY`**, at the cost of extra disk space and slightly slower **`INSERT` / `UPDATE` / `DELETE`** (every write must also update relevant indexes). Don't blindly index every column!

### 5 Practical Query Optimization Habits
1. **Keep `WHERE` sargable (avoid wrapping indexed columns in functions):**
   - Slow: `WHERE EXTRACT(YEAR FROM order_date) = 2024`
   - Fast: `WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'`
2. **Avoid `SELECT *` in application/ETL code** — fetch only the columns you need.
3. **Prefer `UNION ALL` over `UNION`** when duplicates are impossible or acceptable.
4. **Prefer `EXISTS` / `NOT EXISTS` over `IN` / `NOT IN`** for large subqueries and NULL safety.
5. **Inspect real plans with `EXPLAIN (ANALYZE, BUFFERS)`** — never guess why a query is slow! *(Note: `EXPLAIN ANALYZE` actually executes the query; wrap `UPDATE`/`DELETE` in `BEGIN; EXPLAIN ANALYZE ...; ROLLBACK;`!)*

---

## 3. Transactions (TCL) & ACID Properties

A **transaction** groups multiple SQL statements into **one atomic all-or-nothing unit** (e.g., placing an order: insert into `orders` + insert into `order_items` + deduct `products.stock_quantity`).

- **A — Atomicity:** All statements succeed together, or *none* take effect (`ROLLBACK`).
- **C — Consistency:** Every committed transaction satisfies all constraints, keys, and triggers.
- **I — Isolation:** Concurrent transactions don't corrupt each other *(PostgreSQL defaults to `READ COMMITTED`; also supports `REPEATABLE READ` and `SERIALIZABLE`)*.
- **D — Durability:** Once `COMMIT` returns success, changes survive crashes (via PostgreSQL's Write-Ahead Log / WAL).

```sql
BEGIN;
    UPDATE products SET stock_quantity = stock_quantity - 1 WHERE product_id = 1;
    SAVEPOINT after_deduct;
    -- Oops, payment failed! Roll back cleanly to savepoint or abort entire txn:
    ROLLBACK TO SAVEPOINT after_deduct;
ROLLBACK; -- (or COMMIT; when payment succeeds!)
```

---

## 4. Roles & Permissions (DCL — Data Control Language)

Completing our 5 SQL command families from Module 1 — follow the **Principle of Least Privilege** (give BI analysts read-only `SELECT`, never superuser!):

```sql
CREATE ROLE bi_analyst NOLOGIN;
GRANT CONNECT ON DATABASE novamart TO bi_analyst;
GRANT USAGE ON SCHEMA public TO bi_analyst;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO bi_analyst;

-- Revoke access when no longer needed
REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM bi_analyst;
```

> **Security Bonus — Prevent SQL Injection:** In application code (Python, Node, Java), **never** concatenate user input into SQL strings (`"SELECT * FROM users WHERE email = '" + email + "'"`). Always use **parameterized queries** (`$1` / `%s` placeholders).

---

## 5. Modern PostgreSQL Bonus: `JSONB`, Functions & Triggers

- **`JSONB`** stores binary, indexable semi-structured JSON right beside relational columns (`->` returns JSON, `->>` returns text, `@>` checks containment). Check our `product_reviews.metadata` column!
- **User-Defined Functions (`CREATE FUNCTION`)** encapsulate reusable business calculations (e.g., `fn_apply_discount(price, pct)`).
- **Triggers (`CREATE TRIGGER`)** automatically run a trigger function `BEFORE` or `AFTER` an `INSERT`/`UPDATE`/`DELETE` (e.g., auto-logging every product price change to an audit table!).
- **Table Partitioning & Backups (Big Picture):**
  - Range-partition billion-row `orders` tables by `order_date` (`PARTITION BY RANGE (order_date)`) so old partitions drop instantly.
  - Back up any Postgres DB cleanly from the terminal using:
    ```bash
    pg_dump -U root -Fc novamart > novamart_$(date +%F).dump
    pg_restore -U root -d novamart_restore novamart_2025-01-01.dump
    ```

---

**Next Up:** [`04_capstone_project/README.md`](../04_capstone_project/README.md) — solve **10 Real-World Business Analytics & Interview Questions** end-to-end on `novamart`!
