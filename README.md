# SQL Zero to Hero — Complete PostgreSQL Course (`novamart`)

[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14%20%7C%2015%20%7C%2016-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![pgAdmin 4](https://img.shields.io/badge/IDE-pgAdmin%204-2C5AA0)](https://www.pgadmin.org/)
[![Docker Ready](https://img.shields.io/badge/Setup-Docker%20Compose-2496ED?logo=docker&logoColor=white)](./docker-compose.yml)
[![YouTube Playlist](https://img.shields.io/badge/YouTube-SQL%20Course-FF0000?logo=youtube&logoColor=white)](https://www.youtube.com/playlist?list=PL6p9VwbuOT2NgZFnlpvVHw2JlguJwVEIw)

The official companion repository for **Dinesh Guduru's Complete SQL Tutorial (Zero to Hero)** on YouTube ([@dinesh-guduru](https://www.youtube.com/@dinesh-guduru)). Every single SQL script, dataset, constraint test, window function pattern, capstone solution, and practice exercise in this repo is **tested end-to-end on PostgreSQL 16**.

> Whether you are a complete beginner opening a database for the first time, a college student, a Data Analyst, Software Engineer, or preparing for FAANG/Data Engineering SQL interviews — this repo gives you a realistic 7-table e-commerce database (**`novamart`**), one-command Docker setup, deep study guides, **30 graded exercises**, and **10 real-world capstone analytics challenges**.

---

## 2-Minute Quick Start (Docker Compose)

> No Docker? Follow our **macOS & Windows native install guide** in [`setup/00_install_guide.md`](./setup/00_install_guide.md).

```bash
# 1. Clone this repository
git clone https://github.com/DineshGuduru/sql-course.git
cd sql-course

# 2. Start PostgreSQL 16 + pgAdmin 4 (auto-loads the full `novamart` database!)
docker compose up -d
```

Open **http://localhost:8080** in your browser:
- **pgAdmin login:** `admin@admin.com` / `root`
- **Register Server (`pgdb`):** Host = `pgdb` · Port = `5432` · Username = `root` · Password = `root`

---

## Complete Course Roadmap

| Part | Module | Study Guide | Runnable SQL | Related YouTube Video |
| :---: | --- | --- | --- | --- |
| **I** | **01. Database Fundamentals & What Is SQL** | [`01_database_fundamentals/README.md`](./01_database_fundamentals/README.md) | — | [What is a Database \| Types \| DBMS](https://www.youtube.com/watch?v=G6Fqv_I_5ok) |
| **I** | **02. Install Postgres & pgAdmin 4** | [`setup/00_install_guide.md`](./setup/00_install_guide.md) | [`docker-compose.yml`](./docker-compose.yml) | [Docker Setup (Mac)](https://www.youtube.com/watch?v=ra3XURyg3W0) · [Native Setup (Mac)](https://www.youtube.com/watch?v=UbubT-em2PI) |
| **I** | **03. Databases, Tables, DDL & DML** | [`02_sql_for_beginners/readme.md`](./02_sql_for_beginners/readme.md) | [`commands.sql`](./02_sql_for_beginners/commands.sql) · [`ddl/`](./02_sql_basics/ddl/) | *Covered in Complete Masterclass* |
| **II** | **04. `SELECT`, Filtering, Sorting, `GROUP BY`, `HAVING` & Execution Order** | [`02_sql_for_beginners/readme.md`](./02_sql_for_beginners/readme.md) | [`commands.sql`](./02_sql_for_beginners/commands.sql) | *Covered in Complete Masterclass* |
| **II** | **05. `NULL` Logic, Built-In Functions & `CASE WHEN`** | [`02_nulls_functions_and_case_readme.md`](./02_sql_for_beginners/02_nulls_functions_and_case_readme.md) | [`02_nulls_functions_and_case.sql`](./02_sql_for_beginners/02_nulls_functions_and_case.sql) | *New Expanded Module* |
| **III** | **06. Constraints, Identity Columns & Normalization** | [`a_constraints_readme.md`](./03_advanced_sql/a_constraints_readme.md) | [`a1_constraints_and_identity.sql`](./03_advanced_sql/a1_constraints_and_identity.sql) | [Master SQL Constraints](https://www.youtube.com/watch?v=GIybgVK5eBs) |
| **III** | **07. SQL Joins, Anti-Joins & Set Operations** | [`b_joins_readme.md`](./03_advanced_sql/b_joins_readme.md) | [`b2_joins_and_set_operations.sql`](./03_advanced_sql/b2_joins_and_set_operations.sql) | [SQL Joins Made Easy](https://www.youtube.com/watch?v=UqG_I8PJruc) |
| **IV** | **08. Subqueries, `EXISTS`, CTEs & Recursive CTEs** | [`c_subqueries_readme.md`](./03_advanced_sql/c_subqueries_readme.md) | [`c1_subqueries_and_ctes.sql`](./03_advanced_sql/c1_subqueries_and_ctes.sql) | *Expanded with CTEs & Recursive SQL* |
| **IV** | **09. Window Functions Deep Dive** | [`d_window_functions.md`](./03_advanced_sql/d_window_functions.md) | [`d1_window_functions.sql`](./03_advanced_sql/d1_window_functions.sql) | *New Deep-Dive Module* |
| **IV** | **10. Production SQL: Views, Indexes, `EXPLAIN ANALYZE`, ACID, DCL & JSONB** | [`e_production_sql_readme.md`](./03_advanced_sql/e_production_sql_readme.md) | [`e1_production_sql.sql`](./03_advanced_sql/e1_production_sql.sql) | *New Production Module* |
| **V** | **11. Capstone: 10 Real-World Analytics Problems** | [`04_capstone_project/README.md`](./04_capstone_project/README.md) | [`capstone_solutions.sql`](./04_capstone_project/capstone_solutions.sql) | *End-to-End Project* |
| **★** | **Cheat Sheet & 30 Graded Exercises** | [`sql_cheatsheet.md`](./05_practice_and_cheatsheet/sql_cheatsheet.md) · [`exercises.md`](./05_practice_and_cheatsheet/exercises.md) | [`solutions.sql`](./05_practice_and_cheatsheet/solutions.sql) | *Self-Paced Practice* |

---

## The `novamart` E-Commerce Database Schema

Loaded automatically by Docker (or manually via [`setup/01_novamart_full_setup.sql`](./setup/01_novamart_full_setup.sql)): **7 interrelated tables, 790 verified rows**, mathematically exact order totals, natural price ties (for ranking demos), intentional `NULL` phone/comment entries, 1 empty category, 4 zero-order customers, and 5 dead-stock items.

```mermaid
erDiagram
    categories ||--o{ products : contains
    customers ||--o{ orders : places
    employees ||--o{ employees : manages
    employees ||--o{ orders : assists
    orders ||--|{ order_items : includes
    products ||--o{ order_items : sold_in
    customers ||--o{ product_reviews : writes
    products ||--o{ product_reviews : receives

    categories {
        int category_id PK
        varchar category_name UK
        boolean is_active
    }
    products {
        int product_id PK
        varchar product_name
        numeric price
        int stock_quantity
        date created_at
        int category_id FK
    }
    customers {
        int customer_id PK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar phone
        varchar city
        varchar state
        date signup_date
    }
    employees {
        int employee_id PK
        varchar first_name
        varchar last_name
        varchar department
        varchar job_title
        numeric salary
        int manager_id FK
    }
    orders {
        int order_id PK
        int customer_id FK
        date order_date
        date shipped_date
        varchar status
        varchar payment_method
        int sales_rep_id FK
        numeric total_amount
    }
    order_items {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric unit_price
        numeric discount_pct
    }
    product_reviews {
        int review_id PK
        int product_id FK
        int customer_id FK
        int rating
        text comment
        date review_date
        jsonb metadata
    }
```

---

## Repository Structure

```text
sql-course/
├── docker-compose.yml              # One-command PostgreSQL 16 + pgAdmin 4 stack
├── .env.example                    # Local credential template
├── setup/
│   ├── 00_install_guide.md         # Docker Compose, Docker CLI, macOS & Windows setup
│   └── 01_novamart_full_setup.sql   # Master idempotent 7-table seed script (790 rows)
├── 01_database_fundamentals/       # Data, DB vs DBMS, RDBMS vs NoSQL, CRUD, 5 SQL families
├── 02_sql_basics/ddl/              # Standalone starter DDLs (create DB, products, customers)
├── 02_sql_for_beginners/           # Beginner guide, commands.sql, NULLs, functions & CASE WHEN
├── 03_advanced_sql/                # Constraints, Joins, Subqueries/CTEs, Window Functions, Production SQL
├── 04_capstone_project/            # 10 real-world e-commerce analytics briefs + SQL solutions
├── 05_practice_and_cheatsheet/     # Quick-reference cheat sheet + 30 graded exercises + solutions
└── scripts/
    └── verify_all.sh               # Automated PostgreSQL test runner (ON_ERROR_STOP=1)
```

---

## Verify Everything Locally

Want to verify every single `.sql` and `.ddl` file executes with zero errors against your PostgreSQL instance?

```bash
chmod +x scripts/verify_all.sh
./scripts/verify_all.sh
```

---

## How to Get the Most Out of This Course

1. **Type queries yourself** — watching builds familiarity; debugging typos builds mastery.
2. **Highlight one query at a time in pgAdmin 4** before clicking **▶ Execute (`F5`)**.
3. **Attempt the 30 exercises** in [`05_practice_and_cheatsheet/exercises.md`](./05_practice_and_cheatsheet/exercises.md) before checking [`solutions.sql`](./05_practice_and_cheatsheet/solutions.sql).
4. **Found a typo or want to add a practice challenge?** Open an Issue or Pull Request!
5. **Star this repo** if it helped you learn SQL or crack an interview, and subscribe to [Dinesh Guduru on YouTube](https://www.youtube.com/@dinesh-guduru).
