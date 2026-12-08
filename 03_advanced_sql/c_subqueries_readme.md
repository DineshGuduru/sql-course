# SQL Subqueries, `EXISTS`, CTEs & Recursive Queries

> **Companion SQL Script:** [`c1_subqueries_and_ctes.sql`](./c1_subqueries_and_ctes.sql)
> **Requires:** [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql)

What happens when a single `SELECT` isn't enough — when you need the **result of one query** to filter, compute, or build another? That's where **Subqueries** and **Common Table Expressions (CTEs)** shine.

---

## 1. What Is a Subquery?

A **subquery** (inner query) is a `SELECT` nested inside another query (outer query).

```
┌─────────────────────────── OUTER QUERY ───────────────────────────┐
│  SELECT product_name, price FROM products                         │
│  WHERE price > (                                                  │
│      ┌───────────────────── INNER QUERY ─────────────────────┐    │
│      │  SELECT AVG(price) FROM products   -- evaluated first │    │
│      └───────────────────────────────────────────────────────┘    │
│  );                                                               │
└───────────────────────────────────────────────────────────────────┘
```

**Why never hardcode the average?** Databases are alive. If new flagship products are added tomorrow, `WHERE price > 687` goes stale immediately — a subquery computes the true live average every time it runs.

---

## 2. The 3 Core Places to Use Subqueries

### 2.1 `WHERE` Clause (Scalar & Multi-Row)
```sql
-- Scalar subquery: products priced above the catalog average
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- Multi-row subquery with IN: customers who have at least one Delivered order
SELECT customer_id, first_name, last_name
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE status = 'Delivered'
);
```

### 2.2 `FROM` Clause (Derived Tables — **Alias Required!**)
Ideal for **aggregating an aggregation** (e.g., max total revenue across categories):

```sql
SELECT MAX(category_revenue) AS highest_category_revenue
FROM (
    SELECT
        p.category_id,
        SUM(ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2)) AS category_revenue
    FROM order_items oi
    JOIN orders   o ON oi.order_id   = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY p.category_id
) AS category_summary;  -- PostgreSQL REQUIRES an alias here!
```

### 2.3 `SELECT` Clause (Scalar Inline Subquery)
Attaches a single comparison value beside every row:

```sql
SELECT
    first_name || ' ' || last_name AS employee_name,
    department,
    salary,
    (SELECT ROUND(AVG(salary), 2) FROM employees) AS company_avg_salary,
    salary - (SELECT ROUND(AVG(salary), 2) FROM employees) AS diff_from_avg
FROM employees
ORDER BY salary DESC;
```

---

## 3. Correlated Subqueries & `EXISTS`

A **non-correlated** subquery executes once independently. A **correlated** subquery references a column from the outer query (conceptually evaluated per outer row):

```sql
-- Products priced higher than THEIR OWN category's average
SELECT p.product_name, cat.category_name, p.price
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY cat.category_name, p.price DESC;
```

### The Famous `NOT IN` + `NULL` Trap!
If a subquery inside `NOT IN (...)` returns **even a single `NULL`**, the entire `NOT IN` evaluates to `UNKNOWN` and returns **0 rows**!
- Always prefer **`NOT EXISTS`** (short-circuits cleanly AND handles `NULL` safely!):

```sql
-- Safe: Employees who are NOT managers of anyone
SELECT e.employee_id, e.first_name, e.last_name
FROM employees e
WHERE NOT EXISTS (
    SELECT 1
    FROM employees sub
    WHERE sub.manager_id = e.employee_id
)
ORDER BY e.employee_id;
```

---

## 4. Common Table Expressions (`WITH` CTEs)

Deeply nested subqueries read inside-out and quickly become unreadable. **CTEs** flatten multi-step transformations into a clean, top-to-bottom pipeline:

```sql
WITH delivered_revenue AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS order_count,
        SUM(o.total_amount)        AS lifetime_spend
    FROM orders o
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
),
spend_benchmark AS (
    SELECT AVG(lifetime_spend) AS avg_clv
    FROM delivered_revenue
)
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    dr.order_count,
    dr.lifetime_spend,
    ROUND(sb.avg_clv, 2) AS avg_customer_clv
FROM delivered_revenue dr
CROSS JOIN spend_benchmark sb
JOIN customers c ON dr.customer_id = c.customer_id
WHERE dr.lifetime_spend > sb.avg_clv
ORDER BY dr.lifetime_spend DESC;
```

### When to Choose What?
- **Quick single-value lookup in `WHERE`:** Scalar subquery is crisp.
- **2+ transformation steps, reused intermediate result, or interview clarity:** Always use **CTEs**!
- **Existence checks (especially negative checks):** **`EXISTS` / `NOT EXISTS`**.

---

## 5. Recursive CTEs (`WITH RECURSIVE`)

Walk hierarchical or tree-structured data (org charts, nested categories, bills of materials) using two parts joined by `UNION ALL`:
1. **Anchor member** (base case — e.g., the CEO with `manager_id IS NULL`)
2. **Recursive member** (joins back to the CTE until no new rows match)

```sql
WITH RECURSIVE org_chart AS (
    -- 1. Anchor: CEO at depth 1
    SELECT
        employee_id,
        first_name || ' ' || last_name AS employee_name,
        job_title,
        manager_id,
        1 AS org_level,
        (first_name || ' ' || last_name)::TEXT AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- 2. Recursive step: direct reports of current level
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name,
        e.job_title,
        e.manager_id,
        oc.org_level + 1,
        oc.reporting_path || ' -> ' || e.first_name || ' ' || e.last_name
    FROM employees e
    JOIN org_chart oc ON e.manager_id = oc.employee_id
)
SELECT org_level, employee_name, job_title, reporting_path
FROM org_chart
ORDER BY org_level, reporting_path;
```

---

**Next Up:** [`d_window_functions.md`](./d_window_functions.md) — Window Functions Deep Dive (`OVER`, `PARTITION BY`, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`/`LEAD`, Window Frames)!
