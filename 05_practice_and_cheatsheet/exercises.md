# 30 Graded SQL Practice Exercises (`novamart`)

> **Verified Solutions:** [`solutions.sql`](./solutions.sql) *(Try every problem before peeking!)*
> **Setup Required:** Load [`setup/01_novamart_full_setup.sql`](../setup/01_novamart_full_setup.sql) into `novamart`.

---

## Level 1 — Beginner (Exercises 1–10)

1. **Full Catalog Preview:** Retrieve the first 10 products showing only `product_id`, `product_name`, and `price`, sorted by `product_id` ascending.
2. **Unique Customer States:** List all unique `state` values from `customers`, sorted alphabetically.
3. **High-Ticket Items:** Find all products priced strictly above `$1,500`, sorted from most expensive to cheapest.
4. **Range Filtering:** List all products priced between `$100` and `$300` (inclusive), ordered by `price` ascending, then `product_name` ascending.
5. **Case-Insensitive Search:** Find all products whose `product_name` contains `'pro'` (case-insensitive).
6. **Missing Contact Info:** Find all customers whose `phone` number is `NULL`.
7. **Inventory Valuation:** For the top 5 products by total inventory value (`price * stock_quantity`), display `product_name`, `price`, `stock_quantity`, and `inventory_value`.
8. **Basic Aggregates:** Compute total count of products, minimum price, maximum price, average price (rounded to 2 decimals), and total units in stock.
9. **Customer Geography:** Count how many customers live in each `city`. Show only cities with **4 or more** customers, sorted highest count first.
10. **2024 Orders:** Count how many non-cancelled orders were placed in calendar year `2024` using an index-friendly date range filter.

---

## Level 2 — Intermediate (Exercises 11–20)

11. **`COALESCE` Formatting:** Show every customer's full name (`first_name || ' ' || last_name`), `email`, and `phone` (replacing `NULL` with `'Missing'`). Sort so missing phones appear first.
12. **Price Tier Buckets (`CASE WHEN`):** Count how many products fall into `Under $100`, `$100–$999`, and `$1,000+`.
13. **Orders by Month & Status Pivot:** For each year (`2023`, `2024`), show total orders, delivered orders, cancelled orders, and cancellation rate %.
14. **Products with Category Names (`INNER JOIN`):** Display category name, product count, average price (rounded to 2 decimals), and max price per category. Only show categories with average price `> $500`.
15. **Empty Categories (`LEFT ANTI-JOIN`):** Find all categories in `categories` that currently have **0 products**.
16. **Customers Without Orders:** List `customer_id`, full name, and `city` for every customer who has never placed an order.
17. **Employee → Manager Directory (`SELF JOIN`):** Show every employee's name, job title, and their manager's name (display `'CEO / No Manager'` if `NULL`).
18. **2023 vs. 2024 Buyers (`INTERSECT`):** Find `customer_id`s of customers who placed at least one non-cancelled order in **both** 2023 and 2024.
19. **Average Shipping Speed by State:** Join `orders` and `customers` to find the average days between `order_date` and `shipped_date` per `state` (only shipped/delivered orders).
20. **Top Reviewed Products:** Find all products that have **at least 2 reviews**, showing `product_name`, review count, and average rating rounded to 2 decimals.

---

## Level 3 — Advanced & Interview-Style (Exercises 21–30)

21. **Above Category Average (Correlated Subquery):** List products priced strictly higher than the average price of *their own* category, alongside that category's average price.
22. **Non-Managers (`NOT EXISTS` — avoid `NOT IN` NULL trap!):** List all employees who do **not** manage anyone else.
23. **Employee Salary vs. Department Average (Window `AVG`):** Show every employee's name, department, salary, department average salary, and difference (`salary - dept_avg`) without collapsing rows.
24. **Tie-Handling Comparison:** For the `'Smart Watches'` category, show `product_name`, `price`, `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` ordered by `price DESC`.
25. **2nd Highest Priced Product per Category:** Return the product(s) with the **2nd highest distinct price** in every category (`DENSE_RANK() = 2`).
26. **Latest Order per Customer (Deduplication):** Return each ordering customer's single most recent order (`order_id`, `order_date`, `total_amount`, `status`).
27. **Customer Cumulative Spend (Running Total):** For `customer_id = 101`, list every non-cancelled order chronologically with a running cumulative total spend.
28. **Month-over-Month Revenue Change (`LAG`):** Compute monthly non-cancelled revenue in `2024` alongside prior month revenue and MoM % change.
29. **Full Category Range (`FIRST_VALUE` & `LAST_VALUE`):** For every `'Monitors'` product, display the most expensive monitor and the cheapest monitor in the category on every row *(remember the frame clause!)*.
30. **JSONB + Recursive CTE Bonus:**
    - **30a (JSONB):** Find the total number of `'iOS'` vs `'Android'` vs `'Web'` reviews from `product_reviews.metadata` where `helpful_votes >= 20`.
    - **30b (Recursive CTE):** Count how many total direct **and indirect** reports sit under `Meera Subramanian` (`employee_id = 2`) or `Arjun Malhotra` (`employee_id = 3`).
