-- =============================================================================
-- Module 08: SQL Joins & Set Operations (PostgreSQL 16 Verified)
-- Video: https://www.youtube.com/watch?v=UqG_I8PJruc
-- Requires: setup/01_novamart_full_setup.sql loaded in `public`
-- =============================================================================

-- =============================================================================
-- PART A: SMALL VISUAL SANDBOX (6 Apple Products x 5 Categories)
-- Uses temporary tables so `public.products` and `public.categories` stay clean!
-- =============================================================================

CREATE TEMP TABLE demo_categories (
    category_id        INTEGER PRIMARY KEY,
    category_name      VARCHAR(50) UNIQUE NOT NULL,
    is_active_category BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TEMP TABLE demo_products (
    product_id     INTEGER PRIMARY KEY,
    product_name   VARCHAR(255) NOT NULL,
    price          NUMERIC(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    created_at     DATE NOT NULL,
    category_id    INTEGER -- FK intentionally omitted so category_id = 7 demonstrates orphan rows
);

INSERT INTO demo_categories (category_id, category_name, is_active_category) VALUES
    (1, 'Accessories',   TRUE),
    (2, 'Laptops',       TRUE),
    (3, 'Wearables',     TRUE),
    (4, 'Mobile',        TRUE),
    (5, 'Entertainment', FALSE);

INSERT INTO demo_products (product_id, product_name, price, stock_quantity, created_at, category_id) VALUES
    (1, 'iPhone 15',             999.00,  50, '2023-01-15', 4),
    (2, 'MacBook Pro 16',       2499.00,  40, '2023-02-01', 2),
    (3, 'AirPods Pro 3rd Gen',   249.00, 150, '2023-02-10', 1),
    (4, 'Apple Watch Series 9',  399.00,  80, '2023-03-01', 3),
    (5, 'Apple AirTag',           29.00, 120, '2023-04-05', 7), -- Unmatched!
    (6, 'Apple HomePod',         299.00,  70, '2023-05-20', 7); -- Unmatched!

-- 1. INNER JOIN (4 matching rows) — `JOIN` is shorthand for `INNER JOIN`
SELECT p.product_id, p.product_name, p.category_id AS prod_cat_id, c.category_name
FROM demo_products p
INNER JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY p.product_id;

-- 2. LEFT JOIN (all 6 products; AirTag & HomePod get NULL category_name)
SELECT p.product_id, p.product_name, p.category_id AS prod_cat_id, c.category_name
FROM demo_products p
LEFT JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY p.product_id;

-- 3. RIGHT JOIN (all 5 categories; Entertainment gets NULL product_name)
SELECT p.product_id, p.product_name, c.category_id, c.category_name
FROM demo_products p
RIGHT JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY c.category_id;

-- 4. FULL OUTER JOIN (7 rows — everything from both tables)
SELECT p.product_id, p.product_name, c.category_id, c.category_name
FROM demo_products p
FULL OUTER JOIN demo_categories c ON p.category_id = c.category_id
ORDER BY p.product_id NULLS LAST, c.category_id;

-- 5. ON vs WHERE trap with extra join predicates (`is_active_category`)
-- Preserves all 6 left rows:
SELECT p.product_name, c.category_name, c.is_active_category
FROM demo_products p
LEFT JOIN demo_categories c
       ON p.category_id = c.category_id
      AND c.is_active_category = TRUE
ORDER BY p.product_id;

-- CAREFUL: Filtering the right table in WHERE turns LEFT JOIN into INNER JOIN (drops rows 5 & 6!):
SELECT p.product_name, c.category_name, c.is_active_category
FROM demo_products p
LEFT JOIN demo_categories c ON p.category_id = c.category_id
WHERE c.is_active_category = TRUE
ORDER BY p.product_id;

-- 6. LEFT ANTI-JOIN (only orphan products with no valid category)
SELECT p.product_id, p.product_name, p.category_id
FROM demo_products p
LEFT JOIN demo_categories c ON p.category_id = c.category_id
WHERE c.category_id IS NULL;

-- 7. FULL ANTI-JOIN (only unmatched rows from EITHER side)
SELECT p.product_name, c.category_name
FROM demo_products p
FULL OUTER JOIN demo_categories c ON p.category_id = c.category_id
WHERE p.product_id IS NULL OR c.category_id IS NULL;

-- 8. CROSS JOIN (6 x 5 = 30 rows)
SELECT COUNT(*) AS cross_join_row_count
FROM demo_products p
CROSS JOIN demo_categories c;

-- =============================================================================
-- PART B: REAL-WORLD MULTI-TABLE JOINS ON `novamart`
-- =============================================================================

-- 9. 5-table e-commerce order invoice join
SELECT
    o.order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2) AS line_total
FROM orders o
JOIN customers   c   ON o.customer_id = c.customer_id
JOIN order_items oi  ON o.order_id    = oi.order_id
JOIN products    p   ON oi.product_id = p.product_id
JOIN categories  cat ON p.category_id = cat.category_id
WHERE o.status = 'Delivered'
ORDER BY o.order_date DESC, o.order_id, oi.order_item_id
LIMIT 15;

-- 10. Anti-Join #1: Categories with ZERO products (`Smart Home`)
SELECT c.category_id, c.category_name, c.is_active
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
WHERE p.product_id IS NULL;

-- 11. Anti-Join #2: Customers who have NEVER placed an order
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name, c.city, c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- 12. Anti-Join #3: Dead-stock products (never ordered)
SELECT p.product_id, p.product_name, cat.category_name, p.price, p.stock_quantity
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;

-- 13. SELF JOIN: Employee -> Manager directory (LEFT JOIN preserves CEO!)
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.department,
    e.job_title,
    COALESCE(m.first_name || ' ' || m.last_name, 'None (Top-Level)') AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- 14. Practical SELF JOIN: Pairs of products in the same category with identical prices
SELECT
    cat.category_name,
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    p1.price
FROM products p1
JOIN products p2
  ON p1.category_id = p2.category_id
 AND p1.price = p2.price
 AND p1.product_id < p2.product_id  -- Avoid self-pairs and reversed duplicates!
JOIN categories cat ON p1.category_id = cat.category_id
ORDER BY cat.category_name, p1.price DESC;

-- =============================================================================
-- PART C: SET OPERATIONS (UNION, UNION ALL, INTERSECT, EXCEPT)
-- =============================================================================

-- 15. UNION ALL: Unified contact directory (customers + employees)
SELECT first_name || ' ' || last_name AS full_name, email, 'Customer' AS contact_type FROM customers
UNION ALL
SELECT first_name || ' ' || last_name AS full_name, email, 'Employee' AS contact_type FROM employees
ORDER BY contact_type, full_name
LIMIT 15;

-- 16. UNION vs UNION ALL row count check on 2023 vs 2024 buyers
SELECT 'UNION (distinct buyers)' AS op, COUNT(*) AS rows_returned FROM (
    SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2023
    UNION
    SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024
) u
UNION ALL
SELECT 'UNION ALL (includes repeat rows)', COUNT(*) FROM (
    SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2023
    UNION ALL
    SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024
) ua;

-- 17. INTERSECT: Loyal customers who bought in BOTH 2023 and 2024
SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2023 AND status <> 'Cancelled'
INTERSECT
SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024 AND status <> 'Cancelled'
ORDER BY customer_id;

-- 18. EXCEPT: Churned customers who bought in 2023 but NOT in 2024
SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2023 AND status <> 'Cancelled'
EXCEPT
SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024 AND status <> 'Cancelled'
ORDER BY customer_id;
