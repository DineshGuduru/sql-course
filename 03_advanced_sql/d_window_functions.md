# SQL Window Functions — Complete Deep Dive (PostgreSQL)

> **Companion SQL Script:** [`d1_window_functions.sql`](./d1_window_functions.sql)
> **Requires:** [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql)

If there is **one** topic that separates beginner SQL from Data Engineer / Senior Analyst / FAANG interview SQL, it is **Window Functions**. Once the mental model clicks, queries that used to require painful self-joins and nested subqueries become effortless, readable, and fast.

---

## Table of Contents

1. [The Core Intuition: `GROUP BY` vs. Window Functions](#1-the-core-intuition-group-by-vs-window-functions)
2. [Full Anatomy of `OVER (...)`](#2-full-anatomy-of-over-)
3. [Aggregate Window Functions (`SUM`, `AVG`, `COUNT`, `MIN`, `MAX`)](#3-aggregate-window-functions-sum-avg-count-min-max)
4. [Ranking Functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`](#4-ranking-functions-row_number-rank-dense_rank-ntile)
5. [Distribution Functions: `PERCENT_RANK` & `CUME_DIST`](#5-distribution-functions-percent_rank--cume_dist)
6. [Value / Offset Functions: `LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, `NTH_VALUE`](#6-value--offset-functions-lag-lead-first_value-last_value-nth_value)
7. [Window Frames: `ROWS` vs. `RANGE` vs. `GROUPS` *(+ The `LAST_VALUE` Trap!)*](#7-window-frames-rows-vs-range-vs-groups--the-last_value-trap)
8. [Named `WINDOW` Clauses (DRY SQL)](#8-named-window-clauses-dry-sql)
9. [Where Window Functions Fit in SQL's Order of Execution](#9-where-window-functions-fit-in-sqls-order-of-execution)
10. [5 Must-Know Real-World & Interview Patterns](#10-5-must-know-real-world--interview-patterns)

---

## 1. The Core Intuition: `GROUP BY` vs. Window Functions

- **`GROUP BY` collapses rows:** 100 products across 11 categories → **11 output rows**. You lose individual product details (`product_name`, `price`).
- **A Window Function preserves every row:** 100 products → **still 100 output rows**, with the group-level calculation attached beside each row!

```
Input: `employees` (Data dept — 5 rows)
┌────────────────┬────────┐
│ Arjun Malhotra │ 195000 │
│ Divya Krishnan │ 152000 │     GROUP BY department          OVER (PARTITION BY department)
│ Dinesh Varma   │ 135000 │  ─────────────────────────►   ────────────────────────────────────►
│ Harsha Vardhan │ 115000 │   ┌──────┬──────────┐          ┌────────────────┬────────┬──────────┐
│ Anjali Menon   │ 115000 │   │ Data │ 142400.0 │ (1 row)  │ Arjun Malhotra │ 195000 │ 142400.0 │
└────────────────┴────────┘   └──────┴──────────┘          │ Divya Krishnan │ 152000 │ 142400.0 │
                                                           │ Dinesh Varma   │ 135000 │ 142400.0 │
                                                           │ Harsha Vardhan │ 115000 │ 142400.0 │
                                                           │ Anjali Menon   │ 115000 │ 142400.0 │
                                                           └────────────────┴────────┴──────────┘
                                                                        (all 5 rows kept!)
```

Think of each row looking out through a **"window"** of related rows (`PARTITION BY`), sorted in a specific sequence (`ORDER BY`), optionally narrowed to a sliding slice (`ROWS BETWEEN ...`).

---

## 2. Full Anatomy of `OVER (...)`

```sql
function_name ( [arguments] )
OVER (
    [ PARTITION BY col1, col2 ]        -- Splits rows into independent buckets (like GROUP BY without collapsing)
    [ ORDER BY col3 ASC|DESC ]         -- Defines row ordering inside each partition
    [ ROWS | RANGE | GROUPS
      BETWEEN frame_start AND frame_end ]  -- Defines which subset of the partition each row sees
)
```

Every part inside `OVER (...)` is **optional**:
- `OVER ()` → one single window covering the **entire** result set.
- `OVER (PARTITION BY category)` → separate bucket per category, unordered.
- `OVER (PARTITION BY category ORDER BY price DESC)` → separate bucket per category, sorted highest-to-lowest price.

---

## 3. Aggregate Window Functions (`SUM`, `AVG`, `COUNT`, `MIN`, `MAX`)

You already know `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`! Adding `OVER (...)` turns any of them into a window function:

```sql
SELECT
    cat.category_name,
    p.product_name,
    p.price,
    ROUND(AVG(p.price) OVER (PARTITION BY cat.category_name), 2) AS category_avg_price,
    ROUND(p.price - AVG(p.price) OVER (PARTITION BY cat.category_name), 2) AS diff_from_cat_avg,
    ROUND(
        100.0 * p.price / SUM(p.price) OVER (PARTITION BY cat.category_name),
        2
    ) AS pct_of_cat_price_sum
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
ORDER BY cat.category_name, p.price DESC;
```

> **Subtle Detail — Adding `ORDER BY` to `SUM()` changes its meaning!**
> - `SUM(rev) OVER (PARTITION BY year)` → **Total** revenue for the entire year on every row.
> - `SUM(rev) OVER (PARTITION BY year ORDER BY month)` → **Running (cumulative) total** up to the current month!

---

## 4. Ranking Functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`

Suppose the **Games** category in `novamart` has tied prices (`70, 60, 60, 60, 50, 50, 40, 40, 40, 25`). Look at how all four ranking functions behave on ties:

| `product_name` | `price` | `ROW_NUMBER()` | `RANK()` | `DENSE_RANK()` | `NTILE(4)` |
| --- | :---: | :---: | :---: | :---: | :---: |
| Elden Ring | 70.00 | **1** | **1** | **1** | 1 |
| Ghost of Tsushima | 60.00 | **2** | **2** | **2** | 1 |
| Red Dead Redemption 2 | 60.00 | **3** | **2** | **2** | 1 |
| Zelda: Breath of the Wild | 60.00 | **4** | **2** | **2** | 2 |
| God of War (2018) | 50.00 | **5** | **5** *(skips 3, 4!)* | **3** *(no gap!)* | 2 |
| The Witcher 3 | 50.00 | **6** | **5** | **3** | 2 |
| Grand Theft Auto V | 40.00 | **7** | **7** *(skips 6!)* | **4** | 3 |
| Horizon Zero Dawn | 40.00 | **8** | **7** | **4** | 3 |
| Marvels Spider-Man | 40.00 | **9** | **7** | **4** | 4 |
| Hades | 25.00 | **10** | **10** | **5** | 4 |

### When to Choose Each Function
- **`ROW_NUMBER()`** — Strictly unique `1, 2, 3, ...`. Use for **pagination**, **deduplication**, and picking *exactly* 1 winner per group *(add a deterministic tie-breaker like `product_id`!)*.
- **`RANK()`** — Olympic medal style (`1, 2, 2, 2, 5`). Gaps preserve how many rows sit above you.
- **`DENSE_RANK()`** — No gaps (`1, 2, 2, 2, 3`). Use when asked for the **"2nd highest salary"** or **"top 3 price tiers per category"**.
- **`NTILE(n)`** — Splits ordered rows into `n` roughly equal buckets (e.g., `NTILE(4)` for quartiles, `NTILE(10)` for deciles, RFM scoring).

```sql
SELECT
    p.product_name,
    p.price,
    ROW_NUMBER() OVER (ORDER BY p.price DESC, p.product_name) AS row_num,
    RANK()       OVER (ORDER BY p.price DESC)                 AS rnk,
    DENSE_RANK() OVER (ORDER BY p.price DESC)                 AS dense_rnk,
    NTILE(4)     OVER (ORDER BY p.price DESC, p.product_name) AS price_quartile
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Games';
```

---

## 5. Distribution Functions: `PERCENT_RANK` & `CUME_DIST`

- **`PERCENT_RANK()`** = `(rank - 1) / (total_rows - 1)` → range `[0, 1]` (what fraction of rows fall *strictly before* this row).
- **`CUME_DIST()`** = `(rows <= current_row) / total_rows` → range `(0, 1]` (cumulative percentile including ties).

---

## 6. Value / Offset Functions: `LAG`, `LEAD`, `FIRST_VALUE`, `LAST_VALUE`, `NTH_VALUE`

| Function | Signature | What It Returns |
| --- | --- | --- |
| **`LAG`** | `LAG(expr, offset=1, default=NULL)` | Value from a **previous** row in the partition |
| **`LEAD`** | `LEAD(expr, offset=1, default=NULL)` | Value from a **following** row in the partition |
| **`FIRST_VALUE`** | `FIRST_VALUE(expr)` | First value in the current **window frame** |
| **`LAST_VALUE`** | `LAST_VALUE(expr)` | Last value in the current **window frame** *(see trap below!)* |
| **`NTH_VALUE`** | `NTH_VALUE(expr, n)` | The *n*-th value in the current **window frame** |

### Classic Example: Month-over-Month (MoM) Revenue Growth with `LAG()`
```sql
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS sales_month,
        SUM(total_amount)                     AS revenue
    FROM orders
    WHERE status <> 'Cancelled'
    GROUP BY 1
)
SELECT
    sales_month,
    revenue,
    LAG(revenue, 1) OVER (ORDER BY sales_month) AS prev_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_month))
              / NULLIF(LAG(revenue) OVER (ORDER BY sales_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month;
```

---

## 7. Window Frames: `ROWS` vs. `RANGE` vs. `GROUPS` *(+ The `LAST_VALUE` Trap!)*

A **frame clause** specifies *which subset of rows inside the partition* to include relative to the current row:

```
  UNBOUNDED PRECEDING    ───►  Very first row of the partition
  N PRECEDING            ───►  N rows (or value range) before current row
  CURRENT ROW            ───►  The current row itself
  N FOLLOWING            ───►  N rows (or value range) after current row
  UNBOUNDED FOLLOWING    ───►  Very last row of the partition
```

### Mode Differences (`ROWS` vs. `RANGE` vs. `GROUPS`)
- **`ROWS`**: Physical row count (e.g., `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` = strictly 3 physical rows: moving average!).
- **`RANGE`** *(default when `ORDER BY` is present!)*: Logical **value peers** (ties in `ORDER BY` are grouped together! Also supports intervals like `RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW` in PostgreSQL 11+!).
- **`GROUPS`** *(PostgreSQL 11+)*: Counts distinct peer *groups* of `ORDER BY` values.

### THE #1 WINDOW FUNCTION TRAP: `LAST_VALUE()`'s Default Frame!
Whenever you write `ORDER BY` inside `OVER (...)` **without** an explicit frame, SQL silently applies:
```sql
RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
```
So `LAST_VALUE(product_name) OVER (PARTITION BY cat ORDER BY price DESC)` stops at **`CURRENT ROW`** — returning each row's *own* name instead of the cheapest product in the category!

**The Fix:** Explicitly extend the frame to `UNBOUNDED FOLLOWING`:
```sql
LAST_VALUE(p.product_name) OVER (
    PARTITION BY c.category_name
    ORDER BY p.price DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS cheapest_in_category
```

### Common Frame Recipes

| Goal | Frame Clause |
| --- | --- |
| Running (cumulative) total | `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` |
| 3-month rolling moving average | `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` |
| Centered 3-point smoothing | `ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING` |
| True whole-partition `LAST_VALUE` / `NTH_VALUE` | `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` |
| Trailing 30-day calendar sum (even with missing days!) | `RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW` |

---

## 8. Named `WINDOW` Clauses (DRY SQL)

Avoid repeating the exact same `OVER (...)` definition 4 times using PostgreSQL's `WINDOW` clause (placed after `HAVING`, before `ORDER BY`):

```sql
SELECT
    c.category_name,
    p.product_name,
    p.price,
    ROW_NUMBER() OVER cat_price AS rn,
    RANK()       OVER cat_price AS rnk,
    DENSE_RANK() OVER cat_price AS drnk,
    FIRST_VALUE(p.product_name) OVER cat_price AS flagship_item
FROM products p
JOIN categories c ON p.category_id = c.category_id
WINDOW cat_price AS (PARTITION BY c.category_name ORDER BY p.price DESC)
ORDER BY c.category_name, rn;
```

---

## 9. Where Window Functions Fit in SQL's Order of Execution

```
FROM / JOIN → WHERE → GROUP BY → HAVING → [WINDOW FUNCTIONS / SELECT] → DISTINCT → ORDER BY → LIMIT
```

Because window functions run **after `WHERE` and `HAVING`**, you **cannot** filter on them directly inside `WHERE`!

```sql
-- FAILS in PostgreSQL: ERROR: window functions are not allowed in WHERE
SELECT product_name, price
FROM products
WHERE DENSE_RANK() OVER (PARTITION BY category_id ORDER BY price DESC) <= 3;

-- WORKS: Wrap inside a CTE (or subquery), then filter in the outer WHERE!
-- (Note: Snowflake/BigQuery/DuckDB also offer `QUALIFY`; PostgreSQL uses the CTE pattern.)
WITH ranked AS (
    SELECT
        category_id,
        product_name,
        price,
        DENSE_RANK() OVER (PARTITION BY category_id ORDER BY price DESC) AS drnk
    FROM products
)
SELECT * FROM ranked WHERE drnk <= 3;
```

---

## 10. 5 Must-Know Real-World & Interview Patterns

All 5 are written and verified inside [`d1_window_functions.sql`](./d1_window_functions.sql):

1. **Top-N per Group:** Top 3 most expensive products (or highest-revenue products) inside every category (`CTE + DENSE_RANK()`).
2. **Deduplication (Latest Record per Entity):** Grab each customer's **most recent** order (`ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, order_id DESC) = 1`).
3. **Time Between Events:** Days elapsed since each customer's *previous* order (`order_date - LAG(order_date) OVER (...)`).
4. **Running Total & Pareto (80/20) Revenue Share:** Identify the top categories driving 80% of cumulative `novamart` revenue.
5. **Consecutive Streaks (Gaps & Islands):** Detect consecutive active purchasing months per customer using the classic `month_index - ROW_NUMBER()` island trick!

---

**Next Up:** [`e_production_sql_readme.md`](./e_production_sql_readme.md) — Views, Materialized Views, Indexes, `EXPLAIN ANALYZE`, Transactions (ACID), DCL & JSONB!
