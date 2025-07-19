# SQL Joins Explained

Hey everyone, In this video, we're going to explore the different types of joins in SQL and see how they work in practice.

### Why Joins

"Why do we even need joins?" Well, think about it. In most real-world databases, your information isn't stored in just one massive table. Instead, it's often broken down into multiple, smaller, more manageable tables, each focusing on a specific set of data.

For example, you might have one table containing products information like product_name, and another table listing the product_category. But what if you want to see a list of all products along with the product category? That's where joins come in!

In simple terms, SQL joins allow us to combine data from two or more tables based on a related column between them, giving us a complete view of our data.

Now before we dive into the details, remember that joins in SQL are not a one-size-fits-all solution. As you'll see, there are various types of joins available. While the basic concept of combining tables is pretty simple to grasp, becoming expert in joins comes down to understanding which kind of join to use in different scenarios to achieve the exact results you need. and this is one of the very important topics for the SQL interviews as well as your daily job if your job is to deal with SQL.

let's first create two simple tables and get some understanding of what data we have in those 2 tables. Imagine we have a table called **Employees** which stores information about the employees, their hire date and the department id they belong to, and another table called **Departments** which tells us department and the location of the department.

Here's how our **Employees** and **Departments** table look:
```sql
-- DDL (Data Definition Language)

-- Drop tables if they already exist to ensure a clean slate
-- Order matters for dropping: drop tables with foreign keys first.
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- 1. Create Departments Table
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50) UNIQUE NOT NULL,
    location VARCHAR(50) -- This column will now hold country names
);

-- 2. Create Employees Table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department_id INT, -- This column will be the foreign key
    hire_date DATE
);


-- DML (Data Manipulation Language)

-- Insert data into the Departments table with country names for location
INSERT INTO departments (department_id, department_name, location) VALUES
(101, 'Human Resources', 'India'),
(102, 'Engineering', 'UK'),
(103, 'Sales', 'India'),
(104, 'Marketing', 'Ireland'),
(105, 'Research', 'India'),       -- No employees assigned to this department
(106, 'Customer Support', 'Ireland'); -- No employees assigned to this department

-- Insert data into the Employees table (names remain Indian as requested previously)
INSERT INTO employees (employee_id, employee_name, department_id, hire_date) VALUES
(1, 'Aisha Sharma', 101, '2020-01-15'),
(2, 'Bharat Kumar', 102, '2021-03-20'),
(3, 'Chitra Singh', 102, '2022-06-10'),
(4, 'Deepak Patel', 103, '2019-11-01'),
(5, 'Esha Gupta', 104, '2023-08-25'),
(6, 'Farhan Khan', NULL, '2024-01-05'), -- Employee with no assigned department
(7, 'Geeta Devi', 999, '2023-02-14'), -- Employee with a department_id that does not exist
(8, 'Harish Rao', 101, '2021-09-30');
```

let's first create two simple tables and get some good understanding of what data we have in those 2 tables. Imagine we have a table called **Products** which stores information about the items or products we sell, and another table called **Categories** which tells us what type of product each item belongs to.

Here's how our **Products** and **Categories** table look:

```sql
-- Drop tables if they exist to ensure a clean slate
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

-- Create categories table
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL,
    is_active_category BOOLEAN DEFAULT TRUE -- New column added here
);

-- Create products table
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category_id INTEGER REFERENCES categories(category_id)
);

-- Insert sample data into Categories
INSERT INTO categories (category_id, category_name, is_active_category) VALUES
(1, 'Electronics', TRUE),
(2, 'Accessories', TRUE),
(3, 'Books', TRUE),
(4, 'Furniture', FALSE),      -- A category with no matching products, but is "active" (conceptually inactive, but for demonstration, let's say it's just not assigned products)
(5, 'Discontinued Line', FALSE); -- A clearly inactive/discontinued category with no products

-- Insert sample data into Products
INSERT INTO products (product_id, product_name, description, price, stock_quantity, created_at, category_id) VALUES
(1, 'Laptop', 'Powerful laptop for everyday use', 1200.00, 50, '2023-01-15', 1),
(2, 'Mouse', 'Ergonomic wireless mouse', 25.00, 200, '2023-02-01', 2),
(3, 'Keyboard', 'Mechanical gaming keyboard', 75.00, 150, '2023-02-10', 2),
(4, 'Tablet', '10-inch portable tablet', 300.00, 80, '2023-03-01', 1),
(5, 'Smartphone', 'Latest model smartphone', 800.00, 120, '2023-04-05', 1),
(6, 'Monitor', '27-inch 4K display', 450.00, 70, '2023-05-20', NULL), -- Product with no category
(7, 'Software Suite', 'Productivity software package', 199.99, 100, '2023-06-01', 6); -- Product with a non-existent category_id
```

1. INNER JOIN (The Common Ground)
2. 
Think of an INNER JOIN as finding the common ground between two tables. It only returns rows where there is a match in both tables based on the specified joining condition. In our case, we can join Products and Categories on the category_id column.

Here's the SQL query for an INNER JOIN:

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id AS product_category_id, -- Using alias to avoid confusion with c.category_id
    c.category_id,
    c.category_name
FROM Products p
INNER JOIN Categories c ON p.category_id = c.category_id;
Output:

| product_id | product_name | product_category_id | category_id | category_name |
|------------|--------------|---------------------|-------------|---------------|
| 1          | Laptop       | 1                   | 1           | Electronics   |
| 2          | Mouse        | 2                   | 2           | Accessories   |
| 3          | Keyboard     | 2                   | 2           | Accessories   |
| 4          | Tablet       | 1                   | 1           | Electronics   |
| 5          | Smartphone   | 1                   | 1           | Electronics   |   
```

Notice that the 'Monitor' from the Products table is not included because its category_id is NULL, and there's no matching NULL in the Categories table. 
Also, 'Books' from the Categories table is not shown because no product in the Products table has a category_id of 3.

2. LEFT JOIN (Everything from the Left, and Matches from the Right)
Imagine you want to see all the products, and if they have a category, you want to see that too. This is where LEFT JOIN comes in handy. It returns all rows from the left table (in our case, Products) and the matching rows from the right table (Categories). If there's no match in the right table, it will put NULL values for the columns from the right table.

Here's the SQL for a LEFT JOIN:

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id AS product_category_id,
    c.category_id,
    c.category_name
FROM Products p
LEFT JOIN Categories c ON p.category_id = c.category_id;
Output:

product_id	product_name	product_category_id	category_id	category_name
1	Laptop	1	1	Electronics
2	Mouse	2	2	Accessories
3	Keyboard	2	2	Accessories
4	Tablet	1	1	Electronics
5	Smartphone	1	1	Electronics
6	Monitor	NULL	NULL	NULL
```

See? Now 'Monitor' is included, but its category_name is NULL because there's no matching category_id in the Categories table.

3. RIGHT JOIN (Everything from the Right, and Matches from the Left)
RIGHT JOIN is the opposite of LEFT JOIN. It returns all rows from the right table (Categories) and the matching rows from the left table (Products). If there's no match in the left table, it will put NULL for the columns from the left table.

Here's the SQL for a RIGHT JOIN:

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    c.category_id AS category_table_category_id, -- Using alias here too
    c.category_name
FROM Products p
RIGHT JOIN Categories c ON p.category_id = c.category_id;
Output:

product_id	product_name	category_id	category_table_category_id	category_name
1	Laptop	1	1	Electronics
2	Mouse	2	2	Accessories
3	Keyboard	2	2	Accessories
4	Tablet	1	1	Electronics
5	Smartphone	1	1	Electronics
NULL	NULL	NULL	3	Books
```

Now, 'Books' is included, but its product_name is NULL because there are no products in the Products table with a category_id of 3. We've aliased c.category_id as category_table_category_id for clarity.

4. FULL OUTER JOIN (Everything from Both Tables)
A FULL OUTER JOIN aims to bring everything from both tables. It returns all rows from the left table and all rows from the right table. If there's a match, it combines the columns. If there's no match in either table, it puts NULL for the missing values.

Here's the SQL for a FULL OUTER JOIN:

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id AS product_category_id,
    c.category_id,
    c.category_name
FROM Products p
FULL OUTER JOIN Categories c ON p.category_id = c.category_id;
Output:

product_id	product_name	product_category_id	category_id	category_name
1	Laptop	1	1	Electronics
2	Mouse	2	2	Accessories
3	Keyboard	2	2	Accessories
4	Tablet	1	1	Electronics
5	Smartphone	1	1	Electronics
6	Monitor	NULL	NULL	NULL
NULL	NULL	NULL	3	Books
```
Export to Sheets
This output shows us all products and all categories, indicating where there are matches and where there aren't.

Important Note: Not all database systems support FULL OUTER JOIN. For example, older versions of MySQL might not have direct support for it. 
In such cases, you can often achieve the same result using a combination of LEFT JOIN, RIGHT JOIN, and UNION ALL.

5. CROSS JOIN (Every Possible Combination)
A CROSS JOIN is a bit different. It doesn't require a joining condition. Instead, it creates every possible combination of rows from the first table with every row from the second table. It's like taking each item from the first list and pairing it with every item from the second list.

Here's the SQL for a CROSS JOIN:

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    c.category_id,
    c.category_name
FROM Products p
CROSS JOIN Categories c;
Output (showing only a few rows as it will be quite long):

product_id	product_name	category_id	category_id	category_name
1	Laptop	1	1	Electronics
1	Laptop	1	2	Accessories
1	Laptop	1	3	Books
2	Mouse	2	1	Electronics
2	Mouse	2	2	Accessories
2	Mouse	2	3	Books
3	Keyboard	2	1	Electronics
3	Keyboard	2	2	Accessories
3	Keyboard	2	3	Books
...	...	...	...	...
6	Monitor	NULL	1	Electronics
6	Monitor	NULL	2	Accessories
6	Monitor	NULL	3	Books
```

As you can see, each product is now combined with every category.

SELF JOIN:

Host: Finally, let's briefly touch upon the SELF JOIN. A self join is used to join a table to itself. This is useful when you have hierarchical data within a single table, for example, employees and their managers in an employee table. You would essentially treat the table as two separate tables and join them based on a relationship within the table itself, like an EmployeeID and a ManagerID column.


Key Takeaways:
INNER JOIN: Returns only matching rows from both tables.
LEFT JOIN: Returns all rows from the left table and matching rows from the right table (with NULL for non-matches from the right).
RIGHT JOIN: Returns all rows from the right table and matching rows from the left table (with NULL for non-matches from the left).
FULL OUTER JOIN: Returns all rows from both tables, with NULL where there are no matches.
CROSS JOIN: Returns every possible combination of rows from both tables.
SELF JOIN: 

Understanding joins is crucial for working effectively with relational databases. They allow you to combine and analyze data from different tables in meaningful ways. Practice writing these queries with different tables to solidify your understanding. Dhanyavaad!
