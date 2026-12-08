# Module 01 — Database Fundamentals & What Is SQL?

> **Video Lesson:** [What is a Database | Types | DBMS](https://www.youtube.com/watch?v=G6Fqv_I_5ok) (10:21)

Before writing a single line of SQL, let's build rock-solid intuition for **data**, **databases**, **DBMS**, **tables**, and **SQL**.

---

## 1. What Is Data?

**Data** is any raw piece of information or fact — text, numbers, dates, images, audio, video, or PDFs.

Data enters databases in two main ways:
1. **User-generated data:** Filling out a signup form, placing an online order, liking an Instagram post, sending an email, saving a phone contact.
2. **Machine / sensor-generated data:** Smartwatches recording heart rate every minute, GPS location pings, IoT temperature sensors, server & network logs.

Every modern industry runs on databases:
- **E-Commerce (`novamart`):** Products, inventory counts, customer addresses, orders, payments, reviews.
- **Banking:** Account balances, transaction ledgers, loan schedules, fraud checks.
- **Social Media:** User profiles, follower graphs, posts, comments, direct messages.
- **Healthcare & Education:** Patient records, prescriptions, student grades, course enrollments.

---

## 2. Database vs. DBMS

- **Database (DB):** An organized electronic container that stores structured data so it can be **accessed, protected, modified, and analyzed** efficiently.
- **DBMS (Database Management System):** The software application you use to create, manage, secure, and query one or more databases (e.g., PostgreSQL, MySQL, Oracle, SQL Server).

```
  [ You / Application ]
           │  writes SQL query
           ▼
  [ pgAdmin 4 / SQL Client ]
           │  sends query over port 5432
           ▼
  [ PostgreSQL (RDBMS Server) ]
     ├── Database: postgres  (default system DB)
     └── Database: novamart   (our e-commerce DB)
            └── Schema: public  (logical namespace / folder)
                   ├── Table: categories
                   ├── Table: products
                   ├── Table: customers
                   ├── Table: orders
                   ├── Table: order_items
                   ├── Table: employees
                   └── Table: product_reviews
```

### Understanding the Hierarchy: `Server → Database → Schema → Table`
Think of a company running multiple isolated environments (`dev`, `staging`, `prod`) on one server:
- **Database** = an entire Excel workbook (isolated container)
- **Schema** = a folder grouping related tables inside a database (PostgreSQL's default is `public`)
- **Table** = a single worksheet tab inside the workbook
- **Column (Field / Attribute)** = vertical property (`product_name`, `price`, `category_id`)
- **Row (Record / Tuple)** = horizontal entry (one specific product, e.g., `Laptop X100`)

---

## 3. Relational (SQL) vs. Non-Relational (NoSQL) Databases

| Feature | Relational (SQL / RDBMS) | Non-Relational (NoSQL) |
| --- | --- | --- |
| **Data Model** | Structured tables (rows & columns) linked via keys | Documents (JSON), Key-Value, Wide-Column, or Graph |
| **Schema** | Fixed, enforced schema (`CREATE TABLE`, constraints) | Flexible / schema-on-read |
| **Query Language** | Standardized **SQL** | Vendor-specific APIs / query languages |
| **Transactions** | Strong **ACID** guarantees by default | Often tuned for horizontal scale & eventual consistency |
| **Best For** | Banking, e-commerce orders, inventory, analytics, ERP | Caching, real-time logs, unstructured catalogs, social graphs |
| **Examples** | **PostgreSQL**, MySQL, SQL Server, Oracle, SQLite | MongoDB, Redis, Cassandra, DynamoDB, Neo4j |

> **This course uses PostgreSQL** — the world's most advanced open-source relational database — and the concepts transfer seamlessly to MySQL, SQL Server, Oracle, Snowflake, BigQuery, Redshift, and DuckDB.

---

## 4. What Is SQL? ("SQL" vs. "Sequel")

**SQL** stands for **Structured Query Language**.
- In the 1970s, IBM originally called it **SEQUEL** (*Structured English Query Language*). Because of a trademark conflict, the name was shortened to **SQL**. Both pronunciations (*"ess-cue-ell"* and *"sequel"*) are widely used in industry!
- SQL is a **declarative** language: you describe *what* data you want, and the database engine's query planner figures out *how* to fetch it efficiently.

### CRUD Operations
Almost every software application performs four core operations on data:

| Letter | Operation | Real-World Example | Primary SQL Command |
| :---: | --- | --- | --- |
| **C** | **Create** | Sign up a new user / add a product | `INSERT` (`CREATE` for objects) |
| **R** | **Read** | Browse catalog / pull revenue report | `SELECT` |
| **U** | **Update** | Change password / discount a product | `UPDATE` |
| **D** | **Delete** | Cancel item / remove obsolete record | `DELETE` |

---

## 5. The 5 Categories of SQL Commands

You will practice **all five** categories hands-on throughout this course:

| Category | Full Name | Purpose | Key Commands |
| --- | --- | --- | --- |
| **DDL** | Data Definition Language | Define & modify database *structure* (objects) | `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME` |
| **DML** | Data Manipulation Language | Add, edit, or delete *rows inside* tables | `INSERT`, `UPDATE`, `DELETE`, `MERGE` |
| **DQL** | Data Query Language | Retrieve & analyze data (read-only) | `SELECT` |
| **TCL** | Transaction Control Language | Group changes into safe all-or-nothing units | `BEGIN`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` |
| **DCL** | Data Control Language | Manage user access & security permissions | `GRANT`, `REVOKE` |

> **Next Step:** Follow [`setup/00_install_guide.md`](../setup/00_install_guide.md) to install PostgreSQL 16 and pgAdmin 4, then jump into [`02_sql_for_beginners/readme.md`](../02_sql_for_beginners/readme.md)!
