-- =============================================================================
-- Module 10: SQL Window Functions — Complete Runnable Script (PostgreSQL 16)
-- Companion guide: 03_advanced_sql/d_window_functions.md
-- Requires: setup/01_novamart_full_setup.sql loaded in `public`
-- =============================================================================

-- =============================================================================
-- 1. GROUP BY (COLLAPSES ROWS) vs WINDOW FUNCTION (PRESERVES EVERY ROW)
-- =============================================================================

-- GROUP BY collapses 15 employees into 5 department summary rows:
SELECT department, COUNT(*) AS headcount, ROUND(AVG(salary), 2) AS dept_avg_salary
FROM employees
GROUP BY department
ORDER BY dept_avg_salary DESC;

-- Window function keeps ALL 15 rows while attaching department & company averages!
SELECT
    first_name || ' ' || last_name AS employee_name,
    department,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS dept_avg_salary,
    ROUND(AVG(salary) OVER (), 2)                        AS company_avg_salary,
    ROUND(salary - AVG(salary) OVER (PARTITION BY department), 2) AS vs_dept_avg,
    ROUND(100.0 * salary / SUM(salary) OVER (PARTITION BY department), 2) AS pct_of_dept_payroll
FROM employees
ORDER BY department, salary DESC;

-- =============================================================================
-- 2. RANKING FUNCTIONS ON REAL PRICE TIES (Games Category)
--    Notice how ROW_NUMBER, RANK, DENSE_RANK, and NTILE handle ties!
-- =============================================================================

SELECT
    p.product_name,
    p.price,
    ROW_NUMBER() OVER (ORDER BY p.price DESC, p.product_name) AS row_num,
    RANK()       OVER (ORDER BY p.price DESC)                 AS rnk,
    DENSE_RANK() OVER (ORDER BY p.price DESC)                 AS dense_rnk,
    NTILE(4)     OVER (ORDER BY p.price DESC, p.product_name) AS price_quartile
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Games'
ORDER BY p.price DESC, p.product_name;

-- Distribution functions: PERCENT_RANK and CUME_DIST on employee salaries
SELECT
    first_name || ' ' || last_name AS employee_name,
    department,
    salary,
    ROUND((PERCENT_RANK() OVER (ORDER BY salary))::NUMERIC, 3) AS pct_rank,
    ROUND((CUME_DIST()    OVER (ORDER BY salary))::NUMERIC, 3) AS cume_dist
FROM employees
ORDER BY salary DESC;

-- =============================================================================
-- 3. #1 INTERVIEW PATTERN: TOP-N PER GROUP (CTE + DENSE_RANK)
--    Top 3 most expensive price ranks in EVERY category
-- =============================================================================

WITH ranked_products AS (
    SELECT
        c.category_name,
        p.product_name,
        p.price,
        DENSE_RANK() OVER (PARTITION BY c.category_name ORDER BY p.price DESC) AS price_rank
    FROM products p
    JOIN categories c ON p.category_id = c.category_id
)
SELECT category_name, price_rank, product_name, price
FROM ranked_products
WHERE price_rank <= 3
ORDER BY category_name, price_rank, product_name;

-- Classic "2nd Highest Salary per Department" (handles ties cleanly!)
WITH dept_salaries AS (
    SELECT
        department,
        first_name || ' ' || last_name AS employee_name,
        salary,
        DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS sal_rank
    FROM employees
)
SELECT department, employee_name, salary
FROM dept_salaries
WHERE sal_rank = 2
ORDER BY department, employee_name;

-- =============================================================================
-- 4. DEDUPLICATION PATTERN: MOST RECENT ORDER PER CUSTOMER (ROW_NUMBER = 1)
-- =============================================================================

WITH customer_orders_ranked AS (
    SELECT
        o.customer_id,
        o.order_id,
        o.order_date,
        o.status,
        o.total_amount,
        ROW_NUMBER() OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_date DESC, o.order_id DESC
        ) AS rn
    FROM orders o
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    cor.order_id      AS latest_order_id,
    cor.order_date    AS latest_order_date,
    cor.status,
    cor.total_amount
FROM customer_orders_ranked cor
JOIN customers c ON cor.customer_id = c.customer_id
WHERE cor.rn = 1
ORDER BY cor.order_date DESC
LIMIT 15;

-- =============================================================================
-- 5. OFFSET / VALUE FUNCTIONS: LAG() & LEAD()
-- =============================================================================

-- 5a. Month-over-Month (MoM) Revenue Growth %
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS sales_month,
        COUNT(*)                              AS order_count,
        SUM(total_amount)                     AS revenue
    FROM orders
    WHERE status <> 'Cancelled'
    GROUP BY 1
)
SELECT
    sales_month,
    order_count,
    revenue,
    LAG(revenue, 1)  OVER (ORDER BY sales_month) AS prev_month_rev,
    LEAD(revenue, 1) OVER (ORDER BY sales_month) AS next_month_rev,
    revenue - LAG(revenue, 1) OVER (ORDER BY sales_month) AS mom_delta,
    ROUND(
        100.0 * (revenue - LAG(revenue, 1) OVER (ORDER BY sales_month))
              / NULLIF(LAG(revenue, 1) OVER (ORDER BY sales_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY sales_month;

-- 5b. Days Between Consecutive Orders per Customer (Repeat Purchase Cadence)
WITH spaced_orders AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS prev_order_date
    FROM orders
    WHERE status <> 'Cancelled'
)
SELECT
    customer_id,
    order_id,
    prev_order_date,
    order_date,
    (order_date - prev_order_date) AS days_since_prev_order
FROM spaced_orders
WHERE prev_order_date IS NOT NULL
ORDER BY customer_id, order_date
LIMIT 20;

-- =============================================================================
-- 6. FIRST_VALUE, LAST_VALUE (THE DEFAULT FRAME TRAP!) & NTH_VALUE
-- =============================================================================

SELECT
    c.category_name,
    p.product_name,
    p.price,
    FIRST_VALUE(p.product_name) OVER (
        PARTITION BY c.category_name ORDER BY p.price DESC, p.product_id
    ) AS flagship_product,
    -- TRAP! Default frame stops at CURRENT ROW, so this returns the current row itself!
    LAST_VALUE(p.product_name) OVER (
        PARTITION BY c.category_name ORDER BY p.price DESC, p.product_id
    ) AS buggy_last_value,
    -- FIX! Extend frame to UNBOUNDED FOLLOWING to see the entire partition:
    LAST_VALUE(p.product_name) OVER (
        PARTITION BY c.category_name ORDER BY p.price DESC, p.product_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS true_cheapest_product,
    NTH_VALUE(p.product_name, 2) OVER (
        PARTITION BY c.category_name ORDER BY p.price DESC, p.product_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS second_most_expensive
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name IN ('Laptops', 'iPhones')
ORDER BY c.category_name, p.price DESC, p.product_id;

-- =============================================================================
-- 7. WINDOW FRAMES: RUNNING TOTAL, 3-MONTH ROLLING AVG & ROWS vs RANGE
-- =============================================================================

WITH monthly_revenue AS (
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
    -- Cumulative running total (all time)
    SUM(revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue,
    -- Year-to-date (YTD) running total (resets every January!)
    SUM(revenue) OVER (
        PARTITION BY EXTRACT(YEAR FROM sales_month)
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS ytd_revenue,
    -- 3-month trailing moving average (physical 3 rows)
    ROUND(AVG(revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_3m_avg
FROM monthly_revenue
ORDER BY sales_month;

-- Direct proof of ROWS vs RANGE when duplicate ORDER BY values (ties) exist:
SELECT
    first_name || ' ' || last_name AS employee_name,
    salary,
    SUM(salary) OVER (ORDER BY salary ROWS  BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_sum_rows,
    SUM(salary) OVER (ORDER BY salary RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_sum_range,
    SUM(salary) OVER (ORDER BY salary GROUPS BETWEEN 1 PRECEDING AND CURRENT ROW)        AS sum_prev_and_cur_group
FROM employees
WHERE department IN ('Data', 'Sales')
ORDER BY salary, employee_name;

-- =============================================================================
-- 8. NAMED `WINDOW` CLAUSE (Cleaner, DRY queries)
-- =============================================================================

SELECT
    c.category_name,
    p.product_name,
    p.price,
    ROW_NUMBER() OVER cat_w AS rn,
    RANK()       OVER cat_w AS rnk,
    DENSE_RANK() OVER cat_w AS drnk,
    ROUND(AVG(p.price) OVER (PARTITION BY c.category_name), 2) AS cat_avg
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Monitors'
WINDOW cat_w AS (PARTITION BY c.category_name ORDER BY p.price DESC)
ORDER BY rn;

-- =============================================================================
-- 9. PARETO (80/20) CUMULATIVE REVENUE SHARE BY CATEGORY
-- =============================================================================

WITH cat_rev AS (
    SELECT
        cat.category_name,
        SUM(ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2)) AS revenue
    FROM order_items oi
    JOIN orders     o   ON oi.order_id   = o.order_id
    JOIN products   p   ON oi.product_id = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    WHERE o.status <> 'Cancelled'
    GROUP BY cat.category_name
)
SELECT
    category_name,
    revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS rev_share_pct,
    ROUND(
        100.0 * SUM(revenue) OVER (ORDER BY revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
              / SUM(revenue) OVER (),
        2
    ) AS cumulative_rev_pct
FROM cat_rev
ORDER BY revenue DESC;

-- =============================================================================
-- 10. ADVANCED INTERVIEW PATTERN: GAPS & ISLANDS (Consecutive Buying Months)
--     Find each customer's longest streak of consecutive active months!
-- =============================================================================

WITH cust_months AS (
    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', order_date)::DATE AS active_month,
        (EXTRACT(YEAR FROM order_date)::INT * 12 + EXTRACT(MONTH FROM order_date)::INT) AS month_idx
    FROM orders
    WHERE status <> 'Cancelled'
),
islands AS (
    SELECT
        customer_id,
        active_month,
        month_idx - ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY month_idx) AS island_grp
    FROM cust_months
),
streaks AS (
    SELECT
        customer_id,
        MIN(active_month) AS streak_start,
        MAX(active_month) AS streak_end,
        COUNT(*)          AS consecutive_months
    FROM islands
    GROUP BY customer_id, island_grp
)
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    s.streak_start,
    s.streak_end,
    s.consecutive_months
FROM streaks s
JOIN customers c ON s.customer_id = c.customer_id
WHERE s.consecutive_months >= 3
ORDER BY s.consecutive_months DESC, s.streak_start
LIMIT 15;
