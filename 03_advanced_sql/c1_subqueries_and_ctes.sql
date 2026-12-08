-- =============================================================================
-- Module 09: Subqueries, EXISTS, CTEs & Recursive CTEs (PostgreSQL 16 Verified)
-- Requires: setup/01_novamart_full_setup.sql loaded in `public`
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. WHERE CLAUSE SUBQUERIES (Scalar, IN, ANY, ALL)
-- -----------------------------------------------------------------------------

-- 1a. Scalar subquery: products priced above catalog average
SELECT
    product_id,
    product_name,
    price,
    (SELECT ROUND(AVG(price), 2) FROM products) AS catalog_avg
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC
LIMIT 12;

-- 1b. Multi-row subquery with IN: customers who placed at least one high-value order (> $3000)
SELECT customer_id, first_name || ' ' || last_name AS customer_name, city
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE total_amount > 3000 AND status <> 'Cancelled'
)
ORDER BY customer_id;

-- 1c. ALL: products more expensive than EVERY book
SELECT product_name, price
FROM products
WHERE price > ALL (
    SELECT p.price
    FROM products p
    JOIN categories c ON p.category_id = c.category_id
    WHERE c.category_name = 'Books'
)
ORDER BY price ASC
LIMIT 10;

-- -----------------------------------------------------------------------------
-- 2. FROM CLAUSE SUBQUERY (Derived Table — alias is mandatory!)
-- -----------------------------------------------------------------------------

-- Aggregate an aggregation: min / avg / max revenue across categories
SELECT
    COUNT(*)                        AS active_revenue_categories,
    ROUND(MIN(category_revenue), 2) AS lowest_cat_rev,
    ROUND(AVG(category_revenue), 2) AS avg_cat_rev,
    ROUND(MAX(category_revenue), 2) AS highest_cat_rev
FROM (
    SELECT
        cat.category_name,
        SUM(ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2)) AS category_revenue
    FROM order_items oi
    JOIN orders     o   ON oi.order_id   = o.order_id
    JOIN products   p   ON oi.product_id = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    WHERE o.status <> 'Cancelled'
    GROUP BY cat.category_name
) AS category_summary;

-- -----------------------------------------------------------------------------
-- 3. SELECT CLAUSE SUBQUERY (Inline Scalar Subquery)
-- -----------------------------------------------------------------------------

SELECT
    first_name || ' ' || last_name AS employee_name,
    department,
    salary,
    (SELECT ROUND(AVG(salary), 2) FROM employees) AS company_avg_salary,
    salary - (SELECT ROUND(AVG(salary), 2) FROM employees) AS diff_from_company_avg
FROM employees
ORDER BY salary DESC;

-- -----------------------------------------------------------------------------
-- 4. CORRELATED SUBQUERIES
-- -----------------------------------------------------------------------------

-- Products priced strictly higher than THEIR OWN category's average
SELECT
    cat.category_name,
    p.product_name,
    p.price,
    (
        SELECT ROUND(AVG(p2.price), 2)
        FROM products p2
        WHERE p2.category_id = p.category_id
    ) AS category_avg_price
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY cat.category_name, p.price DESC
LIMIT 15;

-- -----------------------------------------------------------------------------
-- 5. EXISTS / NOT EXISTS & THE `NOT IN` + `NULL` TRAP!
-- -----------------------------------------------------------------------------

-- BUGGY PATTERN: returns 0 rows because CEO has manager_id = NULL!
SELECT COUNT(*) AS buggy_not_in_count
FROM employees
WHERE employee_id NOT IN (SELECT manager_id FROM employees);

-- SAFE PATTERN: NOT EXISTS handles NULLs cleanly and returns all 8 individual contributors!
SELECT e.employee_id, e.first_name || ' ' || e.last_name AS employee_name, e.job_title
FROM employees e
WHERE NOT EXISTS (
    SELECT 1
    FROM employees sub
    WHERE sub.manager_id = e.employee_id
)
ORDER BY e.employee_id;

-- EXISTS: Customers who have written at least one 5-star review
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name, c.city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM product_reviews r
    WHERE r.customer_id = c.customer_id
      AND r.rating = 5
)
ORDER BY c.customer_id;

-- -----------------------------------------------------------------------------
-- 6. COMMON TABLE EXPRESSIONS (WITH CTEs) — Single & Chained
-- -----------------------------------------------------------------------------

-- Chained CTE: Find VIP customers above average delivered lifetime spend
WITH delivered_revenue AS (
    SELECT
        o.customer_id,
        COUNT(*)            AS delivered_orders,
        SUM(o.total_amount) AS lifetime_spend,
        MAX(o.order_date)   AS last_order_date
    FROM orders o
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
),
benchmark AS (
    SELECT ROUND(AVG(lifetime_spend), 2) AS avg_clv
    FROM delivered_revenue
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    dr.delivered_orders,
    dr.lifetime_spend,
    b.avg_clv,
    ROUND(dr.lifetime_spend - b.avg_clv, 2) AS above_avg_by
FROM delivered_revenue dr
CROSS JOIN benchmark b
JOIN customers c ON dr.customer_id = c.customer_id
WHERE dr.lifetime_spend > b.avg_clv
ORDER BY dr.lifetime_spend DESC;

-- -----------------------------------------------------------------------------
-- 7. RECURSIVE CTEs (WITH RECURSIVE)
-- -----------------------------------------------------------------------------

-- 7a. Full 4-level company org chart with reporting chain
WITH RECURSIVE org_chart AS (
    -- Anchor member (CEO)
    SELECT
        employee_id,
        first_name || ' ' || last_name AS employee_name,
        department,
        job_title,
        manager_id,
        1 AS org_level,
        (first_name || ' ' || last_name)::TEXT AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive member (direct reports)
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name,
        e.department,
        e.job_title,
        e.manager_id,
        oc.org_level + 1,
        oc.reporting_path || ' -> ' || e.first_name || ' ' || e.last_name
    FROM employees e
    JOIN org_chart oc ON e.manager_id = oc.employee_id
)
SELECT
    org_level,
    REPEAT('  ', org_level - 1) || employee_name AS indented_name,
    job_title,
    reporting_path
FROM org_chart
ORDER BY reporting_path;

-- 7b. Generating a clean monthly calendar spine (alternative to PostgreSQL `generate_series`)
WITH RECURSIVE months AS (
    SELECT DATE '2024-01-01' AS month_start
    UNION ALL
    SELECT (month_start + INTERVAL '1 month')::DATE
    FROM months
    WHERE month_start < DATE '2024-12-01'
)
SELECT
    m.month_start,
    COUNT(o.order_id)               AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS monthly_revenue
FROM months m
LEFT JOIN orders o
       ON DATE_TRUNC('month', o.order_date)::DATE = m.month_start
      AND o.status <> 'Cancelled'
GROUP BY m.month_start
ORDER BY m.month_start;
