# SQL Constraints and Identity Columns

In this video, I will be covering SQL constraints and how to load data with constraints and identity columns.

Let's talk about Constraints and Identity Columns in SQL and how to load data into a table using constraints and Identity columns

## Table of Contents

1.  [Constraints](#constraints)
    * [Primary Key Constraint](#primary-key-constraint)
    * [NOT NULL Constraint](#not-null-constraint)
    * [UNIQUE Constraint](#unique-constraint)
    * [CHECK Constraint](#check-constraint)
    * [DEFAULT Constraint](#default-constraint)
    * [How to Define Constraints](#how-to-define-constraints)
2.  [Load Data with Constraints & Identity Column](#load-data-with-constraints--identity-column)
3.  [Impact of Deleting and Truncating Data on Identity Column](#impact-of-deleting-and-truncating-data-on-identity-column)

### 1. Constraints

So What are constraints ?

SQL constraints are rules we set on tables to keep your data correct. Constraints help you stop bad data from entering your tables and keeps the data consistent. As we discuss further you will get some good understanding of how constraints help us achieve all of this. 

As I said constraints are the rules, there are differet types of rules that will be applied on columns in tables 

and now, Let's look at what they are.

### Primary Key Constraint

THe most nasic and the important one is the primary key constraint

A primary key is a column or a set of columns that helps us uniquely identify each row in a table. It ensures that every row is distinguishable and serves as the basic constraint for relationships between tables.

Here's how you define a primary key when creating a table:

```sql

CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50)
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50)
);
```

In this example, product_id is defined as the primary key. This means that:

Uniqueness: No two rows can have the same product_id.
Not Null: The product_id column cannot contain null values.

Now, let's explore how constraints, particularly primary keys, and identity columns impact how we load data into our tables. We'll also see how to use identity columns to automatically generate unique IDs, making data insertion more efficient.

First, let's examine what happens when we attempt to insert data with duplicate primary key values. In our examples, we'll use product_id as our primary key column and product_name for the product's name.

```sql
insert into products (product_id, product_name, description, price, stock_quantity, created_at, category)
values(1, 'iPhone 15', 'Latest iPhone', 900, 100, to_date('22-08-2023','dd-mm-yyyy'), 'Electronics');

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category)
values(1, 'Macbook Pro', 'Powerful laptop', 2000, 50, to_date('10-02-2021','dd-mm-yyyy'), 'Computers');

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category)
values(1, 'AirPods', 'Wireless earbuds', 400, 200, to_date('15-04-2022','dd-mm-yyyy'), 'Audio');
```

If the product_id column has a primary key constraint, these inserts will fail after the first one. Why? Because primary keys enforce uniqueness, and we're trying to insert multiple rows with the same product_id value of 1. The database will reject these subsequent attempts to insert a row with a duplicate primary key.

To resolve this, we must ensure each row has a unique product_id:

```sql
insert into products (product_id, product_name, description, price, stock_quantity, created_at, category)
values(1, 'iPhone 15', 'Latest iPhone', 900, 100, to_date('22-08-2023','dd-mm-yyyy'), 'Electronics');

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category)
values(2, 'Macbook Pro', 'Powerful laptop', 2000, 50, to_date('10-02-2021','dd-mm-yyyy'), 'Computers');

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category)
values(3, 'AirPods', 'Wireless earbuds', 400, 200, to_date('15-04-2022','dd-mm-yyyy'), 'Audio');
```

Now, each row has a unique product_id, and the inserts will succeed. It's crucial role of primary keys in maintaining data integrity.



```sql
CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50),
    CONSTRAINT products_pk PRIMARY KEY(product_id)
);
```

This achieves the same result, but it explicitly names the constraint products_pk. Naming constraints is a good practice for better database management.

Composite Primary Keys:

Sometimes, a single column isn't enough to uniquely identify a row. In such cases, you can create a composite primary key, which consists of multiple columns.

```sql
CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50),
    CONSTRAINT products_pk PRIMARY KEY(product_id,product_name)
);
```
In this case, the combination of product_id and product_name must be unique for each row. This means that you can have two products with the same product_id or the same product_name, but not both.

NOT NULL Constraint
The NOT NULL constraint ensures that a column cannot contain null values. This is essential for columns that must always have a value.

Example: product_name VARCHAR(255) NOT NULL

UNIQUE Constraint
The UNIQUE constraint ensures that all values in a column or set of columns are unique. Unlike the primary key, it allows null values unless combined with a NOT NULL constraint.

Example: email VARCHAR(255) UNIQUE

CHECK Constraint
The CHECK constraint defines a condition that must be met for the values in a column. It allows you to enforce specific business rules or data validation.

Example: price DECIMAL CHECK (price > 0); --(ensures price is always positive)

DEFAULT Constraint
The DEFAULT constraint provides a default value for a column when no value is specified during an insert.

Example: created_at DATE DEFAULT CURRENT_DATE

Foreign Key

Definition: A foreign key is a column or set of columns in a database table that refers to the primary key of another table.
Purpose:
It establishes a link between two tables, creating a relationship.   
It enforces referential integrity, meaning that the values in the foreign key column must match values in the primary key column of the related table.   
It helps to maintain data consistency.   
Characteristics:
It refers to a primary key in another table.
It can contain null values (unless a NOT NULL constraint is added).
A table can have multiple foreign keys.   
The foreign key column data type should match the primary key column data type of the related table.

   
```sql
-- FOREIGN KEY Constraint
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL
);

-- Insert sample categories
INSERT INTO categories (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Computers'),
(3, 'Audio');

DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category_id INTEGER REFERENCES categories(category_id)
);

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category_id)
values(1, 'iPhone 15', 'Latest iPhone', 900, 100, to_date('22-08-2023','dd-mm-yyyy'), 1);

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category_id)
values(2, 'Macbook Pro', 'Powerful laptop', 2000, 50, to_date('10-02-2021','dd-mm-yyyy'), 2);

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category_id)
values(3, 'AirPods', 'Wireless earbuds', 400, 200, to_date('15-04-2022','dd-mm-yyyy'), 3);

insert into products (product_id, product_name, description, price, stock_quantity, created_at, category_id)
values(4, 'AirPods Pro', 'Wireless earbuds', 400, 200, to_date('15-04-2022','dd-mm-yyyy'), 4);

```

How to Define Constraints
Constraints can be defined when creating a table using the CREATE TABLE statement. They can also be added to an existing table using the ALTER TABLE statement.

```sql
ALTER TABLE products
ADD CONSTRAINT check_stock CHECK (stock_quantity >= 0);
```

In this example, we add a CHECK constraint to ensure that the stock_quantity is never negative.

### 2. Load Data with Constraints & Identity Column


However, manually managing unique IDs can be cumbersome and prone to errors, especially in large datasets. That's where identity columns come into play. An identity column automatically generates unique values for each new row, simplifying the insertion process and ensuring uniqueness.

Let's recreate the products table with an identity column for product_id:

```sql
drop table products;
create table products
(
    product_id int generated always as identity primary key,
    product_name varchar(255) ,
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50)
);
```

Here, product_id int generated always as identity primary key defines product_id as an identity column. The generated always as identity clause instructs the database to automatically generate sequential values for this column whenever a new row is inserted.

Now, let's insert data without explicitly specifying the product_id value:

```sql
insert into products (product_name, description, price, stock_quantity, created_at, category)
values('iPhone 15', 'Latest iPhone', 900, 100, to_date('22-08-2023','dd-mm-yyyy'), 'Electronics');

insert into products (product_name, description, price, stock_quantity, created_at, category)
values('Macbook Pro', 'Powerful laptop', 2000, 50, to_date('10-02-2021','dd-mm-yyyy'), 'Computers');

insert into products (product_name, description, price, stock_quantity, created_at, category)
values('AirPods', 'Wireless earbuds', 400, 200, to_date('15-04-2022','dd-mm-yyyy'), 'Audio');
```

Using default for the product_id column tells the database to use the identity column's generated value. The database will automatically assign unique, sequential IDs to each row, ensuring no duplicates and simplifying data loading

---

### 3. Impact of Deleting and Truncating data on Identity Column

Let's talk about how deleting and truncating data affects identity columns. Understanding these differences is crucial for maintaining data integrity and managing your database effectively.

Deleting Data and Identity Columns:

When you use the DELETE statement to remove rows from a table, the identity column's sequence is generally not reset.

For example, imagine you have a products table with an identity column called product_id. You insert rows with IDs 1, 2, 3, and so on. 
If you then delete the row with product_id = 2, the identity sequence will not revert to 2. The next inserted row will still receive product_id = 4.

```sql
-- Example:
DELETE FROM products WHERE product_id = 2;
INSERT INTO products (product_name) VALUES ('New Product'); -- product_id will be 4
```
This behavior is important because it ensures that you don't accidentally reuse primary key values, which could lead to data integrity issues.

This behavior remains same even if you delete the complete table data

Truncating Data and Identity Columns:

The TRUNCATE TABLE command, on the other hand, does reset the identity column's sequence.

When you truncate a table, you're essentially emptying it and resetting its structure. This includes resetting the identity column's sequence to its initial value. So, if you truncate the products table, the next inserted row will have product_id = 1.


```sql
-- Example:
TRUNCATE TABLE products;
insert into products (product_name, description, price, stock_quantity, created_at, category)
values('First Product', 'Some sample product', 900, 100, to_date('22-08-2023','dd-mm-yyyy'), 'Electronics');
```



