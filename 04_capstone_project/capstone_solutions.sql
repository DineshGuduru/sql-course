-- =============================================================================
-- Module 12: Capstone Project — 10 Verified Solutions on `novamart` (PostgreSQL 16)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Q1. Executive Monthly KPIs: Revenue, MoM Growth %, YTD & 3-Month Rolling Avg
-- -----------------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS sales_month,
        COUNT(*)                              AS order_count,
        COUNT(DISTINCT customer_id)           AS active_customers,
        SUM(total_amount)                     AS revenue
    FROM orders
    WHERE status <> 'Cancelled'
    GROUP BY 1
)
SELECT
    TO_CHAR(sales_month, 'YYYY-MM') AS ym,
    order_count,
    active_customers,
    revenue,
    LAG(revenue) OVER (ORDER BY sales_month) AS prev_month_rev,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_month))
              / NULLIF(LAG(revenue) OVER (ORDER BY sales_month), 0),
        2
    ) AS mom_growth_pct,
    SUM(revenue) OVER (
        PARTITION BY EXTRACT(YEAR FROM sales_month)
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS ytd_revenue,
    ROUND(AVG(revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_3m_avg
FROM monthly
ORDER BY sales_month;

-- -----------------------------------------------------------------------------
-- Q2. Top 3 Best-Selling Products per Category by Net Revenue
-- -----------------------------------------------------------------------------
WITH product_sales AS (
    SELECT
        cat.category_name,
        p.product_id,
        p.product_name,
        SUM(oi.quantity) AS units_sold,
        SUM(ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2)) AS net_revenue
    FROM order_items oi
    JOIN orders     o   ON oi.order_id   = o.order_id
    JOIN products   p   ON oi.product_id = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    WHERE o.status <> 'Cancelled'
    GROUP BY cat.category_name, p.product_id, p.product_name
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY category_name ORDER BY net_revenue DESC) AS rev_rank
    FROM product_sales
)
SELECT category_name, rev_rank, product_name, units_sold, net_revenue
FROM ranked
WHERE rev_rank <= 3
ORDER BY category_name, rev_rank, product_name;

-- -----------------------------------------------------------------------------
-- Q3. Customer Lifetime Value (CLV) & Tier Segmentation
-- -----------------------------------------------------------------------------
WITH cust_metrics AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        c.city,
        c.state,
        COUNT(o.order_id) AS order_count,
        COALESCE(SUM(o.total_amount), 0.00) AS lifetime_spend,
        ROUND(COALESCE(AVG(o.total_amount), 0.00), 2) AS avg_order_value,
        MAX(o.order_date) AS last_order_date
    FROM customers c
    LEFT JOIN orders o
           ON c.customer_id = o.customer_id
          AND o.status <> 'Cancelled'
    GROUP BY c.customer_id, c.first_name, c.last_name, c.city, c.state
)
SELECT
    customer_id,
    customer_name,
    city,
    order_count,
    lifetime_spend,
    avg_order_value,
    last_order_date,
    CASE
        WHEN order_count = 0       THEN 'Inactive'
        WHEN lifetime_spend >= 20000 THEN 'VIP'
        WHEN lifetime_spend >= 10000 THEN 'Gold'
        WHEN lifetime_spend >= 4000  THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM cust_metrics
ORDER BY lifetime_spend DESC, customer_id;

-- -----------------------------------------------------------------------------
-- Q4. Repeat vs. One-Time Buyer Rate
-- -----------------------------------------------------------------------------
WITH buyer_counts AS (
    SELECT customer_id, COUNT(*) AS valid_orders
    FROM orders
    WHERE status <> 'Cancelled'
    GROUP BY customer_id
)
SELECT
    COUNT(*)                                           AS total_ordering_customers,
    COUNT(*) FILTER (WHERE valid_orders = 1)           AS one_time_buyers,
    COUNT(*) FILTER (WHERE valid_orders >= 2)          AS repeat_buyers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE valid_orders >= 2) / NULLIF(COUNT(*), 0), 2) AS repeat_buyer_rate_pct
FROM buyer_counts;

-- -----------------------------------------------------------------------------
-- Q5. Category Revenue Share & Pareto (80/20) Analysis
-- -----------------------------------------------------------------------------
WITH cat_rev AS (
    SELECT
        cat.category_name,
        COUNT(DISTINCT o.order_id) AS orders_with_cat,
        SUM(oi.quantity)           AS units_sold,
        SUM(ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2)) AS net_revenue
    FROM order_items oi
    JOIN orders     o   ON oi.order_id   = o.order_id
    JOIN products   p   ON oi.product_id = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    WHERE o.status <> 'Cancelled'
    GROUP BY cat.category_name
)
SELECT
    category_name,
    orders_with_cat,
    units_sold,
    net_revenue,
    ROUND(100.0 * net_revenue / SUM(net_revenue) OVER (), 2) AS share_pct,
    ROUND(
        100.0 * SUM(net_revenue) OVER (ORDER BY net_revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
              / SUM(net_revenue) OVER (),
        2
    ) AS cumulative_share_pct,
    CASE
        WHEN 100.0 * SUM(net_revenue) OVER (ORDER BY net_revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
                   / SUM(net_revenue) OVER () <= 85.0
        THEN 'Core Revenue Driver'
        ELSE 'Long Tail'
    END AS pareto_group
FROM cat_rev
ORDER BY net_revenue DESC;

-- -----------------------------------------------------------------------------
-- Q6. Inventory & Customer Audit (Dead Stock, Empty Categories, Dormant Users)
-- -----------------------------------------------------------------------------
SELECT 'Empty Category' AS audit_type, category_id::TEXT AS entity_id, category_name AS entity_name
FROM categories c
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.category_id = c.category_id)

UNION ALL

SELECT 'Dead-Stock Product', p.product_id::TEXT, p.product_name
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL

UNION ALL

SELECT 'Dormant Customer', c.customer_id::TEXT, c.first_name || ' ' || c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY audit_type, entity_id;

-- -----------------------------------------------------------------------------
-- Q7. Shipping SLA & Cancellation Rate by Payment Method
-- -----------------------------------------------------------------------------
SELECT
    payment_method,
    COUNT(*)                                                                 AS total_orders,
    COUNT(*) FILTER (WHERE status = 'Delivered')                             AS delivered_orders,
    COUNT(*) FILTER (WHERE status = 'Cancelled')                             AS cancelled_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Cancelled') / NULLIF(COUNT(*), 0), 2) AS cancel_rate_pct,
    ROUND(AVG(shipped_date - order_date) FILTER (WHERE shipped_date IS NOT NULL), 2)     AS avg_days_to_ship,
    COALESCE(SUM(total_amount) FILTER (WHERE status <> 'Cancelled'), 0.00)               AS net_revenue
FROM orders
GROUP BY payment_method
ORDER BY net_revenue DESC;

-- -----------------------------------------------------------------------------
-- Q8. Market Basket Analysis — Top 10 Product Pairs Bought Together
-- -----------------------------------------------------------------------------
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    COUNT(*)        AS co_occurrence_orders
FROM order_items oi1
JOIN order_items oi2
  ON oi1.order_id = oi2.order_id
 AND oi1.product_id < oi2.product_id
JOIN orders   o  ON oi1.order_id   = o.order_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p1.product_name, p2.product_name
HAVING COUNT(*) >= 2
ORDER BY co_occurrence_orders DESC, product_a, product_b
LIMIT 10;

-- -----------------------------------------------------------------------------
-- Q9. Sales Rep Performance Alongside Recursive Org Chart
-- -----------------------------------------------------------------------------
WITH RECURSIVE org AS (
    SELECT
        employee_id,
        first_name || ' ' || last_name AS employee_name,
        department,
        job_title,
        1 AS org_level,
        (first_name || ' ' || last_name)::TEXT AS path
    FROM employees
    WHERE manager_id IS NULL
    UNION ALL
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name,
        e.department,
        e.job_title,
        org.org_level + 1,
        org.path || ' -> ' || e.first_name || ' ' || e.last_name
    FROM employees e
    JOIN org ON e.manager_id = org.employee_id
),
rep_sales AS (
    SELECT
        sales_rep_id,
        COUNT(*)          AS orders_closed,
        SUM(total_amount) AS rep_revenue
    FROM orders
    WHERE status <> 'Cancelled' AND sales_rep_id IS NOT NULL
    GROUP BY sales_rep_id
)
SELECT
    o.org_level,
    o.employee_name,
    o.job_title,
    COALESCE(rs.orders_closed, 0) AS orders_closed,
    COALESCE(rs.rep_revenue, 0.00) AS rep_revenue,
    ROUND(
        100.0 * COALESCE(rs.rep_revenue, 0) / NULLIF(SUM(COALESCE(rs.rep_revenue, 0)) OVER (), 0),
        2
    ) AS pct_of_rep_revenue,
    o.path AS reporting_path
FROM org o
LEFT JOIN rep_sales rs ON o.employee_id = rs.sales_rep_id
WHERE o.department IN ('Executive', 'Sales')
ORDER BY o.org_level, rep_revenue DESC;

-- -----------------------------------------------------------------------------
-- Q10. First-Purchase Cohort Summary & Average Repeat Cadence
-- -----------------------------------------------------------------------------
WITH ordered AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        MIN(order_date) OVER (PARTITION BY customer_id) AS first_order_date,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS prev_order_date
    FROM orders
    WHERE status <> 'Cancelled'
),
labeled AS (
    SELECT
        customer_id,
        order_id,
        EXTRACT(YEAR FROM first_order_date)::INT::TEXT
            || CASE WHEN EXTRACT(MONTH FROM first_order_date) <= 6 THEN '-H1' ELSE '-H2' END AS cohort_half,
        CASE WHEN prev_order_date IS NOT NULL THEN (order_date - prev_order_date) END AS gap_days
    FROM ordered
)
SELECT
    cohort_half,
    COUNT(DISTINCT customer_id) AS cohort_customers,
    COUNT(order_id)             AS total_orders,
    ROUND(COUNT(order_id)::NUMERIC / NULLIF(COUNT(DISTINCT customer_id), 0), 2) AS avg_orders_per_customer,
    ROUND(AVG(gap_days), 1)     AS avg_days_between_orders
FROM labeled
GROUP BY cohort_half
ORDER BY cohort_half;
