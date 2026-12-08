-- =============================================================================
-- Module 11: Production SQL — Views, Materialized Views, Indexes,
--            EXPLAIN ANALYZE, Transactions (TCL), DCL, JSONB, UDFs & Triggers
-- Database: `novamart` (PostgreSQL 16 Verified)
-- =============================================================================

-- =============================================================================
-- 1. VIEWS & MATERIALIZED VIEWS
-- =============================================================================

CREATE OR REPLACE VIEW v_order_details AS
SELECT
    o.order_id,
    o.order_date,
    o.status,
    o.payment_method,
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    c.state,
    cat.category_name,
    p.product_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2) AS line_total
FROM orders o
JOIN customers   c   ON o.customer_id = c.customer_id
JOIN order_items oi  ON o.order_id    = oi.order_id
JOIN products    p   ON oi.product_id = p.product_id
JOIN categories  cat ON p.category_id = cat.category_id;

-- Now analysts write a clean 4-line query instead of repeating a 5-table join!
SELECT category_name, COUNT(DISTINCT order_id) AS orders, SUM(line_total) AS revenue
FROM v_order_details
WHERE status <> 'Cancelled'
GROUP BY category_name
ORDER BY revenue DESC;

-- Materialized View (physically cached rollup)
DROP MATERIALIZED VIEW IF EXISTS mv_monthly_category_revenue;
CREATE MATERIALIZED VIEW mv_monthly_category_revenue AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS sales_month,
    category_name,
    COUNT(DISTINCT order_id)              AS order_count,
    SUM(quantity)                         AS units_sold,
    SUM(line_total)                       AS revenue
FROM v_order_details
WHERE status <> 'Cancelled'
GROUP BY 1, 2
WITH DATA;

-- Unique index enables zero-downtime `REFRESH MATERIALIZED VIEW CONCURRENTLY`
CREATE UNIQUE INDEX idx_mv_mcr_pk ON mv_monthly_category_revenue (sales_month, category_name);
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_monthly_category_revenue;

SELECT * FROM mv_monthly_category_revenue ORDER BY sales_month DESC, revenue DESC LIMIT 10;

-- =============================================================================
-- 2. INDEXES & EXPLAIN ANALYZE (Demonstrated on a 100,000-row table so Postgres
--    genuinely chooses Index Scan over Seq Scan!)
-- =============================================================================

DROP TABLE IF EXISTS perf_events;
CREATE TABLE perf_events (
    event_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    event_type  VARCHAR(20) NOT NULL,
    event_date  DATE NOT NULL,
    amount      NUMERIC(10, 2) NOT NULL
);

INSERT INTO perf_events (customer_id, event_type, event_date, amount)
SELECT
    101 + (g % 5000),
    (ARRAY['view', 'cart', 'purchase', 'refund'])[1 + (g % 4)],
    DATE '2023-01-01' + (g % 730),
    ROUND(((g % 500) + 9.99)::NUMERIC, 2)
FROM generate_series(1, 100000) AS g;

ANALYZE perf_events;

-- BEFORE index: notice `Seq Scan` scanning all 100,000 rows!
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM perf_events WHERE customer_id = 1234 AND event_type = 'purchase';

-- Create a composite B-Tree index matching our filter columns
CREATE INDEX idx_perf_cust_type ON perf_events (customer_id, event_type);
CREATE INDEX idx_perf_event_date ON perf_events (event_date);
ANALYZE perf_events;

-- AFTER index: notice `Index Scan` / `Bitmap Index Scan` — drastically fewer buffers & ms!
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM perf_events WHERE customer_id = 1234 AND event_type = 'purchase';

-- Sargable date range vs non-sargable function wrapper:
EXPLAIN (ANALYZE)
SELECT COUNT(*) FROM perf_events WHERE EXTRACT(YEAR FROM event_date) = 2024;  -- Cannot use B-Tree index

EXPLAIN (ANALYZE)
SELECT COUNT(*) FROM perf_events WHERE event_date >= '2024-01-01' AND event_date < '2025-01-01'; -- Uses index!

-- Partial index for hot subset only (refunds are smaller to index)
CREATE INDEX idx_perf_refunds ON perf_events (event_date) WHERE event_type = 'refund';

DROP TABLE perf_events;

-- =============================================================================
-- 3. TRANSACTIONS (TCL): BEGIN, SAVEPOINT, ROLLBACK, COMMIT
-- =============================================================================

-- Check initial stock of Laptop X100 (product_id = 1)
SELECT product_id, product_name, stock_quantity FROM products WHERE product_id = 1;

BEGIN;
    -- Deduct 2 units during checkout
    UPDATE products SET stock_quantity = stock_quantity - 2 WHERE product_id = 1;
    SELECT product_id, stock_quantity AS stock_inside_txn FROM products WHERE product_id = 1;

    SAVEPOINT after_stock_reserve;

    -- Simulate an accidental bad update — roll back ONLY to the savepoint!
    UPDATE products SET price = 1.00 WHERE product_id = 1;
    ROLLBACK TO SAVEPOINT after_stock_reserve;

    -- Simulate payment gateway declined -> undo the ENTIRE transaction safely!
ROLLBACK;

-- Confirm stock_quantity AND price are 100% unchanged!
SELECT product_id, product_name, price, stock_quantity FROM products WHERE product_id = 1;

-- =============================================================================
-- 4. ROLES & PERMISSIONS (DCL): GRANT / REVOKE
--    Creates a read-only role, grants least-privilege access, then cleans up.
-- =============================================================================

DROP ROLE IF EXISTS novamart_readonly_demo;
CREATE ROLE novamart_readonly_demo NOLOGIN;

GRANT CONNECT ON DATABASE novamart TO novamart_readonly_demo;
GRANT USAGE   ON SCHEMA public    TO novamart_readonly_demo;
GRANT SELECT  ON products, categories, v_order_details TO novamart_readonly_demo;

-- Clean up demo privileges & role
REVOKE ALL PRIVILEGES ON products, categories, v_order_details FROM novamart_readonly_demo;
REVOKE USAGE   ON SCHEMA public    FROM novamart_readonly_demo;
REVOKE CONNECT ON DATABASE novamart FROM novamart_readonly_demo;
DROP ROLE novamart_readonly_demo;

-- =============================================================================
-- 5. MODERN POSTGRESQL: QUERYING `JSONB` DATA (`product_reviews.metadata`)
-- =============================================================================

-- `->` returns JSONB, `->>` returns TEXT, `@>` tests JSON containment
SELECT
    r.review_id,
    p.product_name,
    r.rating,
    r.metadata ->> 'platform'                    AS device_platform,
    (r.metadata ->> 'helpful_votes')::INT        AS helpful_votes,
    (r.metadata ->> 'verified_purchase')::BOOL   AS is_verified,
    r.metadata -> 'tags'                         AS tags_json
FROM product_reviews r
JOIN products p ON r.product_id = p.product_id
WHERE r.metadata @> '{"tags": ["top_review"]}'::jsonb
ORDER BY (r.metadata ->> 'helpful_votes')::INT DESC
LIMIT 10;

-- Aggregate reviews by JSONB platform key
SELECT
    metadata ->> 'platform'                 AS platform,
    COUNT(*)                                AS review_count,
    ROUND(AVG(rating), 2)                   AS avg_rating,
    SUM((metadata ->> 'helpful_votes')::INT) AS total_helpful_votes
FROM product_reviews
GROUP BY 1
ORDER BY review_count DESC;

-- =============================================================================
-- 6. USER-DEFINED FUNCTION (UDF) & PRICE-CHANGE AUDIT TRIGGER
-- =============================================================================

-- Clean reusable SQL function for discounted line total
CREATE OR REPLACE FUNCTION fn_net_price(
    p_unit_price   NUMERIC,
    p_quantity     INTEGER,
    p_discount_pct NUMERIC DEFAULT 0
)
RETURNS NUMERIC
LANGUAGE SQL
IMMUTABLE
AS $$
    SELECT ROUND(p_unit_price * p_quantity * (1 - p_discount_pct / 100.0), 2);
$$;

SELECT fn_net_price(1200.00, 2, 10) AS discounted_total;  -- 2160.00

-- Audit Trigger demo (wrapped in an isolated sandbox schema)
DROP SCHEMA IF EXISTS trigger_lab CASCADE;
CREATE SCHEMA trigger_lab;

CREATE TABLE trigger_lab.items (
    item_id   INTEGER PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    price     NUMERIC(10, 2) NOT NULL
);

CREATE TABLE trigger_lab.price_audit_log (
    audit_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    item_id    INTEGER NOT NULL,
    old_price  NUMERIC(10, 2) NOT NULL,
    new_price  NUMERIC(10, 2) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION trigger_lab.fn_log_price_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.price IS DISTINCT FROM OLD.price THEN
        INSERT INTO trigger_lab.price_audit_log (item_id, old_price, new_price)
        VALUES (OLD.item_id, OLD.price, NEW.price);
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_items_price_audit
AFTER UPDATE ON trigger_lab.items
FOR EACH ROW
EXECUTE FUNCTION trigger_lab.fn_log_price_change();

INSERT INTO trigger_lab.items VALUES (1, 'Laptop X100', 1200.00);
UPDATE trigger_lab.items SET price = 1099.00 WHERE item_id = 1;
UPDATE trigger_lab.items SET price = 1049.00 WHERE item_id = 1;

-- Inspect auto-captured price change history!
SELECT * FROM trigger_lab.price_audit_log ORDER BY audit_id;

-- Cleanup sandbox trigger schema & demo objects
DROP SCHEMA trigger_lab CASCADE;
DROP FUNCTION IF EXISTS fn_net_price(NUMERIC, INTEGER, NUMERIC);
DROP MATERIALIZED VIEW IF EXISTS mv_monthly_category_revenue;
DROP VIEW IF EXISTS v_order_details;
