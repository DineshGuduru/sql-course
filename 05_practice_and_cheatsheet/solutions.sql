-- =============================================================================
-- Verified Solutions for All 30 SQL Practice Exercises (`novamart` / Postgres 16)
-- Companion questions: 05_practice_and_cheatsheet/exercises.md
-- =============================================================================

-- LEVEL 1: BEGINNER

-- Ex 1
SELECT product_id, product_name, price
FROM products
ORDER BY product_id ASC
LIMIT 10;

-- Ex 2
SELECT DISTINCT state
FROM customers
ORDER BY state ASC;

-- Ex 3
SELECT product_name, price
FROM products
WHERE price > 1500
ORDER BY price DESC;

-- Ex 4
SELECT product_name, price
FROM products
WHERE price BETWEEN 100 AND 300
ORDER BY price ASC, product_name ASC;

-- Ex 5
SELECT product_id, product_name, price
FROM products
WHERE product_name ILIKE '%pro%'
ORDER BY product_name;

-- Ex 6
SELECT customer_id, first_name, last_name, email, phone
FROM customers
WHERE phone IS NULL;

-- Ex 7
SELECT product_name, price, stock_quantity, (price * stock_quantity) AS inventory_value
FROM products
ORDER BY inventory_value DESC
LIMIT 5;

-- Ex 8
SELECT
    COUNT(*)             AS total_products,
    MIN(price)           AS min_price,
    MAX(price)           AS max_price,
    ROUND(AVG(price), 2) AS avg_price,
    SUM(stock_quantity)  AS total_stock_units
FROM products;

-- Ex 9
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city
HAVING COUNT(*) >= 4
ORDER BY customer_count DESC, city;

-- Ex 10 (sargable / index-friendly date range!)
SELECT COUNT(*) AS valid_orders_2024
FROM orders
WHERE order_date >= '2024-01-01'
  AND order_date <  '2025-01-01'
  AND status <> 'Cancelled';

-- LEVEL 2: INTERMEDIATE

-- Ex 11
SELECT
    first_name || ' ' || last_name AS full_name,
    email,
    COALESCE(phone, 'Missing')     AS contact_phone
FROM customers
ORDER BY (phone IS NOT NULL), customer_id;

-- Ex 12
SELECT
    CASE
        WHEN price < 100  THEN '1. Under $100'
        WHEN price < 1000 THEN '2. $100-$999'
        ELSE '3. $1,000+'
    END AS price_bucket,
    COUNT(*) AS product_count
FROM products
GROUP BY 1
ORDER BY 1;

-- Ex 13
SELECT
    EXTRACT(YEAR FROM order_date)::INT AS order_year,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE status = 'Delivered') AS delivered_orders,
    COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Cancelled') / NULLIF(COUNT(*), 0), 2) AS cancel_rate_pct
FROM orders
GROUP BY 1
ORDER BY 1;

-- Ex 14
SELECT
    c.category_name,
    COUNT(*)               AS product_count,
    ROUND(AVG(p.price), 2) AS avg_price,
    MAX(p.price)           AS max_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING AVG(p.price) > 500
ORDER BY avg_price DESC;

-- Ex 15
SELECT c.category_id, c.category_name
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
WHERE p.product_id IS NULL;

-- Ex 16
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS full_name, c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Ex 17
SELECT
    e.first_name || ' ' || e.last_name AS employee_name,
    e.job_title,
    COALESCE(m.first_name || ' ' || m.last_name, 'CEO / No Manager') AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- Ex 18
SELECT customer_id FROM orders WHERE order_date >= '2023-01-01' AND order_date < '2024-01-01' AND status <> 'Cancelled'
INTERSECT
SELECT customer_id FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01' AND status <> 'Cancelled'
ORDER BY customer_id;

-- Ex 19
SELECT
    c.state,
    COUNT(*) AS shipped_orders,
    ROUND(AVG(o.shipped_date - o.order_date), 2) AS avg_days_to_ship
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.shipped_date IS NOT NULL
GROUP BY c.state
ORDER BY avg_days_to_ship ASC;

-- Ex 20
SELECT
    p.product_name,
    COUNT(*)                AS review_count,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM product_reviews r
JOIN products p ON r.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(*) >= 2
ORDER BY avg_rating DESC, review_count DESC;

-- LEVEL 3: ADVANCED & INTERVIEW

-- Ex 21
SELECT
    c.category_name,
    p.product_name,
    p.price,
    (SELECT ROUND(AVG(p2.price), 2) FROM products p2 WHERE p2.category_id = p.category_id) AS cat_avg
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.price > (SELECT AVG(p2.price) FROM products p2 WHERE p2.category_id = p.category_id)
ORDER BY c.category_name, p.price DESC;

-- Ex 22
SELECT e.employee_id, e.first_name || ' ' || e.last_name AS employee_name, e.job_title
FROM employees e
WHERE NOT EXISTS (
    SELECT 1 FROM employees sub WHERE sub.manager_id = e.employee_id
)
ORDER BY e.employee_id;

-- Ex 23
SELECT
    first_name || ' ' || last_name AS employee_name,
    department,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS dept_avg,
    ROUND(salary - AVG(salary) OVER (PARTITION BY department), 2) AS diff_from_dept_avg
FROM employees
ORDER BY department, salary DESC;

-- Ex 24
SELECT
    p.product_name,
    p.price,
    ROW_NUMBER() OVER (ORDER BY p.price DESC, p.product_name) AS row_num,
    RANK()       OVER (ORDER BY p.price DESC)                 AS rnk,
    DENSE_RANK() OVER (ORDER BY p.price DESC)                 AS dense_rnk
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Smart Watches'
ORDER BY p.price DESC, p.product_name;

-- Ex 25
WITH ranked AS (
    SELECT
        c.category_name,
        p.product_name,
        p.price,
        DENSE_RANK() OVER (PARTITION BY c.category_name ORDER BY p.price DESC) AS drnk
    FROM products p
    JOIN categories c ON p.category_id = c.category_id
)
SELECT category_name, product_name, price
FROM ranked
WHERE drnk = 2
ORDER BY category_name, product_name;

-- Ex 26
WITH ranked_orders AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        total_amount,
        status,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, order_id DESC) AS rn
    FROM orders
)
SELECT customer_id, order_id, order_date, total_amount, status
FROM ranked_orders
WHERE rn = 1
ORDER BY customer_id;

-- Ex 27
SELECT
    order_id,
    order_date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_spend
FROM orders
WHERE customer_id = 101 AND status <> 'Cancelled'
ORDER BY order_date, order_id;

-- Ex 28
WITH m2024 AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS sales_month,
        SUM(total_amount)                     AS revenue
    FROM orders
    WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
      AND status <> 'Cancelled'
    GROUP BY 1
)
SELECT
    sales_month,
    revenue,
    LAG(revenue) OVER (ORDER BY sales_month) AS prev_month_rev,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_month))
              / NULLIF(LAG(revenue) OVER (ORDER BY sales_month), 0),
        2
    ) AS mom_pct
FROM m2024
ORDER BY sales_month;

-- Ex 29
SELECT
    p.product_name,
    p.price,
    FIRST_VALUE(p.product_name) OVER (
        ORDER BY p.price DESC, p.product_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS most_expensive_monitor,
    LAST_VALUE(p.product_name) OVER (
        ORDER BY p.price DESC, p.product_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS cheapest_monitor
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Monitors'
ORDER BY p.price DESC, p.product_id;

-- Ex 30a (JSONB)
SELECT
    metadata ->> 'platform' AS platform,
    COUNT(*)                AS helpful_reviews
FROM product_reviews
WHERE (metadata ->> 'helpful_votes')::INT >= 20
GROUP BY 1
ORDER BY helpful_reviews DESC;

-- Ex 30b (Recursive CTE: subtree headcount under VP Engineering [2] and VP Data [3])
WITH RECURSIVE sub_tree AS (
    SELECT employee_id AS root_vp_id, first_name || ' ' || last_name AS root_vp_name, employee_id
    FROM employees
    WHERE employee_id IN (2, 3)
    UNION ALL
    SELECT st.root_vp_id, st.root_vp_name, e.employee_id
    FROM employees e
    JOIN sub_tree st ON e.manager_id = st.employee_id
)
SELECT
    root_vp_id,
    root_vp_name,
    COUNT(*) - 1 AS total_direct_and_indirect_reports
FROM sub_tree
GROUP BY root_vp_id, root_vp_name
ORDER BY root_vp_id;
