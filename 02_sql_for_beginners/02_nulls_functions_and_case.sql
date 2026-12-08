-- =============================================================================
-- Module 05: NULL Handling, Built-in Functions & Conditional Logic (CASE WHEN)
-- Database: `novamart` (run setup/01_novamart_full_setup.sql first!)
-- =============================================================================

-- =============================================================================
-- 1. NULL & THREE-VALUED LOGIC (TRUE / FALSE / UNKNOWN)
-- =============================================================================

-- WRONG: `= NULL` ALWAYS returns 0 rows because NULL means "unknown", not a value!
SELECT customer_id, first_name, phone
FROM customers
WHERE phone = NULL;

-- RIGHT: Always use IS NULL / IS NOT NULL
SELECT customer_id, first_name, last_name, phone
FROM customers
WHERE phone IS NULL;

-- COUNT(*) vs COUNT(column) proof:
SELECT
    COUNT(*)     AS total_customers,
    COUNT(phone) AS customers_with_phone,
    COUNT(*) - COUNT(phone) AS missing_phone_count
FROM customers;

-- COALESCE(val1, val2, ...): returns the FIRST non-null argument
SELECT
    customer_id,
    first_name || ' ' || last_name AS full_name,
    COALESCE(phone, 'Not Provided') AS contact_phone
FROM customers
ORDER BY phone NULLS FIRST, customer_id
LIMIT 10;

-- NULLIF(a, b): returns NULL if a = b, otherwise returns a
-- Classic production use: safely prevent division-by-zero errors!
SELECT
    status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- Safe division example with explicit zero denominator
SELECT
    100.0 / NULLIF(0, 0)                  AS safe_null_result,
    COALESCE(100.0 / NULLIF(0, 0), 0.00)  AS safe_zero_fallback;

-- =============================================================================
-- 2. STRING FUNCTIONS
-- =============================================================================

SELECT
    customer_id,
    CONCAT(first_name, ' ', last_name)            AS full_name_concat,
    UPPER(city)                                   AS city_upper,
    LOWER(email)                                  AS email_lower,
    INITCAP('hello from postgresql tutorial')     AS title_case,
    LENGTH(first_name)                            AS first_name_len,
    SPLIT_PART(email, '@', 1)                     AS email_username,
    SPLIT_PART(email, '@', 2)                     AS email_domain,
    SUBSTRING(zip_code FROM 1 FOR 3)              AS zip_prefix,
    REPLACE(COALESCE(phone, 'N/A'), '91-', '+91 ') AS formatted_phone,
    TRIM('   novamart   ')                         AS trimmed_text
FROM customers
ORDER BY customer_id
LIMIT 8;

-- Note: CONCAT skips NULLs gracefully, whereas `||` yields NULL if ANY operand is NULL!
SELECT
    'Aarav' || ' | ' || NULL           AS concat_operator_result,
    CONCAT('Aarav', ' | ', NULL)       AS concat_function_result,
    CONCAT_WS(' | ', 'Aarav', NULL, 'Bangalore') AS concat_ws_clean;

-- =============================================================================
-- 3. NUMERIC & MATH FUNCTIONS
-- =============================================================================

SELECT
    product_name,
    price,
    ROUND(price * 1.18, 2) AS price_with_gst,
    CEIL(price)            AS rounded_up,
    FLOOR(price)           AS rounded_down,
    TRUNC(price, 0)        AS truncated,
    ABS(price - 500)       AS distance_from_500,
    MOD(product_id, 2)     AS is_odd_id
FROM products
WHERE product_id IN (31, 32, 38, 1, 11)
ORDER BY product_id;

-- Watch out for INTEGER division in PostgreSQL!
SELECT
    5 / 2         AS integer_division_truncates,
    5.0 / 2       AS decimal_division_exact,
    ROUND(5::NUMERIC / 2, 2) AS cast_to_numeric;

-- =============================================================================
-- 4. DATE & TIME FUNCTIONS
-- =============================================================================

-- Current date/time helpers
SELECT
    CURRENT_DATE                          AS today,
    CURRENT_TIMESTAMP                     AS now_with_tz,
    NOW()::DATE                           AS now_as_date,
    CURRENT_DATE - INTERVAL '30 days'     AS thirty_days_ago;

-- Extracting parts, truncating to month/quarter, and formatting
SELECT
    order_id,
    order_date,
    shipped_date,
    EXTRACT(YEAR FROM order_date)            AS order_year,
    EXTRACT(MONTH FROM order_date)           AS order_month,
    EXTRACT(DOW FROM order_date)             AS day_of_week_0sun,
    DATE_TRUNC('month', order_date)::DATE    AS month_bucket,
    DATE_TRUNC('quarter', order_date)::DATE  AS quarter_bucket,
    TO_CHAR(order_date, 'Mon YYYY')          AS month_label,
    TO_CHAR(order_date, 'Dy, DD Mon YYYY')   AS pretty_date,
    (shipped_date - order_date)              AS days_to_ship
FROM orders
WHERE shipped_date IS NOT NULL
ORDER BY order_date DESC
LIMIT 10;

-- Employee tenure using AGE()
SELECT
    first_name || ' ' || last_name AS employee_name,
    hire_date,
    AGE(DATE '2025-01-01', hire_date) AS tenure_as_of_2025,
    EXTRACT(YEAR FROM AGE(DATE '2025-01-01', hire_date)) AS completed_years
FROM employees
ORDER BY hire_date;

-- =============================================================================
-- 5. CONDITIONAL LOGIC (CASE WHEN) & CONDITIONAL AGGREGATION
-- =============================================================================

-- Bucketing products into price tiers & stock health labels
SELECT
    product_name,
    price,
    CASE
        WHEN price < 100  THEN 'Budget'
        WHEN price < 800  THEN 'Mid-Range'
        WHEN price < 2000 THEN 'Premium'
        ELSE 'Flagship'
    END AS price_tier,
    stock_quantity,
    CASE
        WHEN stock_quantity = 0   THEN 'Out of Stock'
        WHEN stock_quantity <= 20 THEN 'Low Stock'
        WHEN stock_quantity <= 60 THEN 'Healthy'
        ELSE 'Overstocked'
    END AS stock_status
FROM products
ORDER BY price DESC
LIMIT 15;

-- Counting products inside each price tier (GROUP BY the CASE expression)
SELECT
    CASE
        WHEN price < 100  THEN '1. Budget (<$100)'
        WHEN price < 800  THEN '2. Mid-Range ($100-$799)'
        WHEN price < 2000 THEN '3. Premium ($800-$1999)'
        ELSE '4. Flagship ($2000+)'
    END AS price_tier,
    COUNT(*)             AS product_count,
    ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY 1
ORDER BY 1;

-- Conditional Aggregation (SQL Pivot!) — Order counts by year & status
SELECT
    EXTRACT(YEAR FROM order_date)::INT AS order_year,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    -- PostgreSQL idiomatic equivalent: COUNT(*) FILTER (WHERE ...)
    COUNT(*) FILTER (WHERE status IN ('Pending', 'Processing', 'Shipped')) AS in_flight_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE status = 'Cancelled') / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM orders
GROUP BY 1
ORDER BY 1;

-- Payment method revenue pivot by year
SELECT
    payment_method,
    ROUND(SUM(CASE WHEN EXTRACT(YEAR FROM order_date) = 2023 THEN total_amount ELSE 0 END), 2) AS rev_2023,
    ROUND(SUM(CASE WHEN EXTRACT(YEAR FROM order_date) = 2024 THEN total_amount ELSE 0 END), 2) AS rev_2024,
    ROUND(SUM(total_amount), 2) AS rev_total
FROM orders
WHERE status <> 'Cancelled'
GROUP BY payment_method
ORDER BY rev_total DESC;
