# Module 05 — `NULL` Handling, Built-In Functions & `CASE WHEN`

> **Companion SQL Script:** [`02_nulls_functions_and_case.sql`](./02_nulls_functions_and_case.sql)
> **Requires:** [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql)

Once you know `SELECT` and `WHERE`, these four tools are what turn raw database columns into clean, analytics-ready reports.

---

## 1. Understanding `NULL` (The #1 Beginner Trap)

`NULL` does **not** mean `0`, `''` (empty string), or `FALSE`. It means **missing or unknown**.

Because of SQL's **three-valued logic (`TRUE`, `FALSE`, `UNKNOWN`)**:
- `NULL = NULL` evaluates to `UNKNOWN` (falsy in `WHERE`)!
- `NULL <> 'abc'` also evaluates to `UNKNOWN`!
- Always test with **`IS NULL`** or **`IS NOT NULL`**.

| Function | What It Does | Example |
| --- | --- | --- |
| `IS NULL` / `IS NOT NULL` | Checks whether a value is missing | `WHERE phone IS NULL` |
| `COALESCE(a, b, ...)` | Returns the **first non-null** value | `COALESCE(phone, 'Not Provided')` |
| `NULLIF(a, b)` | Returns `NULL` if `a = b`, else `a` | `revenue / NULLIF(orders, 0)` *(no divide-by-zero!)* |
| `COUNT(*)` vs `COUNT(col)` | `*` counts all rows; `col` skips `NULL`s | `COUNT(*) - COUNT(phone)` gives missing count |

---

## 2. Essential String Functions

- **Combining text:** `CONCAT(first_name, ' ', last_name)` or `CONCAT_WS(' ', ...)` *(ignores `NULL`s, whereas `||` returns `NULL` if any side is `NULL`!)*.
- **Casing:** `UPPER()`, `LOWER()`, `INITCAP()`.
- **Whitespace & length:** `TRIM()`, `LTRIM()`, `RTRIM()`, `LENGTH()`.
- **Slicing & replacing:** `SUBSTRING(col FROM 1 FOR 3)`, `SPLIT_PART(email, '@', 2)`, `REPLACE(col, old, new)`.

---

## 3. Essential Numeric Functions & Integer Division

- `ROUND(x, 2)`, `CEIL(x)`, `FLOOR(x)`, `TRUNC(x, 0)`, `ABS(x)`, `MOD(a, b)`.
- **PostgreSQL Gotcha — Integer Division:** `5 / 2` returns **`2`**, not `2.5`! Multiply by `1.0` or cast (`5::NUMERIC / 2`) whenever computing percentages or averages.

---

## 4. Essential Date & Time Functions (PostgreSQL)

- `CURRENT_DATE`, `NOW()`, `CURRENT_TIMESTAMP`
- `EXTRACT(YEAR FROM order_date)` — returns a numeric year/month/day
- `DATE_TRUNC('month', order_date)::DATE` — snaps every date in a month to its 1st day *(the workhorse for monthly time-series grouping!)*
- `TO_CHAR(order_date, 'Mon YYYY')` — formats dates for display
- `shipped_date - order_date` — returns exact integer days between two `DATE`s
- `AGE(end_date, start_date)` — returns human-readable years/months/days interval
- Date math with `INTERVAL`: `order_date + INTERVAL '7 days'`

---

## 5. Conditional Logic (`CASE WHEN`) & Pivoting

Use `CASE WHEN` like an `if / elif / else` right inside SQL:

```sql
SELECT
    product_name,
    price,
    CASE
        WHEN price < 100  THEN 'Budget'
        WHEN price < 800  THEN 'Mid-Range'
        WHEN price < 2000 THEN 'Premium'
        ELSE 'Flagship'
    END AS price_tier
FROM products;
```

> **Note:** `CASE` evaluates top-to-bottom and stops at the **first** matching `WHEN`. Always include an `ELSE` (otherwise unmatched rows become `NULL`).

### Conditional Aggregation (Creating Pivot Tables in Pure SQL)
```sql
SELECT
    EXTRACT(YEAR FROM order_date)::INT AS order_year,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    COUNT(*) FILTER (WHERE status = 'Cancelled')          AS cancelled_orders
FROM orders
GROUP BY 1
ORDER BY 1;
```
PostgreSQL's `FILTER (WHERE ...)` clause is ANSI SQL standard and even cleaner to read than `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`!

---

**Next Up:** [`03_advanced_sql/a_constraints_readme.md`](../03_advanced_sql/a_constraints_readme.md) — protecting data integrity with Constraints & Identity Columns!
