# Module 12 — Capstone Project: `novamart` E-Commerce Analytics

> **Solutions File:** [`capstone_solutions.sql`](./capstone_solutions.sql)
> **Database Required:** [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql)

Put every skill you learned — `JOIN`s, `CASE WHEN`, `GROUP BY`, `HAVING`, Subqueries, CTEs, Recursive CTEs, Window Functions, Anti-Joins, and `JSONB` — together on **10 real-world Data Analyst & Data Engineer stakeholder questions**.

**Tip:** Try writing each query in pgAdmin 4 *before* opening [`capstone_solutions.sql`](./capstone_solutions.sql)!

---

## Business Brief

You just joined **`novamart`** (an Indian online electronics & lifestyle retailer) as a Data Engineer / Analytics Engineer. Leadership needs 10 SQL queries powering the 2023–2024 executive review dashboard.

> **Standard Revenue Rule:** Exclude `status = 'Cancelled'` unless a question specifically analyzes cancellations. Compute net line revenue as `ROUND(quantity * unit_price * (1 - discount_pct / 100.0), 2)`.

---

## The 10 Executive Questions

| # | Stakeholder Question | Skills Tested | Difficulty |
| :---: | --- | --- | :---: |
| **1** | **Executive Monthly KPI & MoM Growth:** Show monthly order count, total revenue, previous-month revenue, Month-over-Month growth %, YTD running total, and 3-month rolling average for 2023–2024. | `DATE_TRUNC`, CTE, `LAG`, `SUM/AVG OVER` frames | Intermediate–Adv |
| **2** | **Top 3 Best-Selling Products per Category:** Rank products by total net revenue within each category and return the top 3. | Multi-table `JOIN`, `GROUP BY`, CTE, `DENSE_RANK` | Intermediate–Adv |
| **3** | **Customer Lifetime Value (CLV) & Tier Segmentation:** Compute each customer's total spend, order count, average order value (AOV), and classify them into `VIP`, `Gold`, `Silver`, `Bronze`, or `Inactive`. | `LEFT JOIN`, `COALESCE`, `CASE WHEN`, `NTILE` / thresholds | Intermediate |
| **4** | **Repeat vs. One-Time Buyer Rate:** What percentage of ordering customers placed 2+ non-cancelled orders vs. only 1 order? | CTE, Conditional Aggregation (`FILTER`) | Intermediate |
| **5** | **Category Revenue Share & Pareto (80/20) Analysis:** Which categories drive 80% of cumulative revenue? | `SUM OVER ()`, running `SUM OVER (ORDER BY ...)`, `%` share | Advanced |
| **6** | **Dead Stock, Empty Categories & Dormant Customers Audit:** List (a) products never ordered, (b) categories with zero products, and (c) signed-up customers who have never placed an order. | `LEFT ANTI-JOIN` (`WHERE right.id IS NULL`) | Intermediate |
| **7** | **Shipping SLA & Cancellation Rate by Payment Method:** For every payment method, calculate total orders, cancellation rate %, and average days from `order_date` to `shipped_date`. | Date math, `FILTER (WHERE ...)`, `NULLIF` | Intermediate |
| **8** | **Market Basket Analysis (Frequently Bought Together):** Find the top 10 product pairs most frequently purchased inside the *same* order. | `SELF JOIN` on `order_items` (`p1 < p2`), `GROUP BY` | Advanced |
| **9** | **Sales Rep Performance & Org Rollup:** Show every employee's org level + reporting path, and attach total non-cancelled revenue attributed to each Sales Rep (and percent of total rep-assisted sales). | `WITH RECURSIVE`, `LEFT JOIN`, Window `SUM OVER ()` | Advanced |
| **10** | **First-Purchase Cohort Retention Summary:** Group customers by their first order year-half (`2023-H1`, `2023-H2`, `2024-H1`, `2024-H2`) and measure how many returned for a subsequent order plus average days between orders. | `MIN() OVER`, `LAG()`, CTE pipeline | Advanced |

---

## Bonus Challenge
Turn Questions **1** and **2** into a reusable **`MATERIALIZED VIEW`** with a `UNIQUE` index so a BI tool (Looker, Tableau, Power BI, Metabase) can query them in under 1 millisecond!
