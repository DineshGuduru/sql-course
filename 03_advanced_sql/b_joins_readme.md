# SQL Joins Explained

Hey everyone, In this video, we're going to explore the different types of joins in SQL and see how they work in practice.

### Why Joins

Why do we even need joins? Well, consider this: in most real-world databases, information isn't stored in just one massive table. Instead, it's often broken down into multiple, smaller, more manageable tables, each focusing on a specific set of data.

SQL joins allow us to combine data from two or more tables based on a related column, providing a complete view of our information.

For example, imagine you have one table containing product information like product_name, and another table listing product_category. But what if you want to see a list of all products along with their respective product categories? That's precisely where joins become indispensable!

Joins enable us to combine the products table with the categories table using a common, related column, such as category_id. When we perform a join, the category_id will be matched across both tables. This allows the product name to be combined with its corresponding category. For instance, if 'iPhone 15' has category_id 4, and category_id 4 corresponds to 'Mobile' in the categories table, they will be linked. Similarly, 'Macbook Pro' will map to 'Laptops,' 'Airpods' to 'Accessories,' and 'Apple Watch' to 'Wearables.'

All of this data integration is performed in SQL using joins.

Now, before we delve into the details, remember that joins in SQL are not a one-size-fits-all solution. As you'll discover, there are various types of joins available. 

The most basic ones are Inner Join, Left Join, Right Join and Full Join.. 


In this video, we'll focus on what I call the 'Big Four' basic join types: 

LEFT JOIN (or LEFT OUTER JOIN): A LEFT JOIN returns all the rows from the left table (the first table mentioned in your FROM clause) and only the matching rows from the right table. If there's no match in the right table, it will return NULL values for the right table's columns. This is incredibly useful when you want to see everything from one table and any related information from another.

RIGHT JOIN (or RIGHT OUTER JOIN): As you might guess, the RIGHT JOIN is the inverse of the LEFT JOIN. It returns all the rows from the right table and only the matching rows from the left table. Again, NULL values will appear for non-matching columns from the left table. While less frequently used than LEFT JOIN (because you can often achieve the same result by simply swapping your tables and using a LEFT JOIN), it's important to understand its functionality.

FULL JOIN (or FULL OUTER JOIN): A FULL JOIN returns all rows when there is a match in one of the tables. This means it combines the results of both LEFT JOIN and RIGHT JOIN. If a row in the left table doesn't have a match in the right table, it will still be included, with NULLs for the right table's columns. Similarly, if a row in the right table doesn't have a match in the left, it's included with NULLs for the left table's columns. Use a FULL JOIN when you want to see everything from both tables, regardless of whether a match exists.

These four- INNER, LEFT, RIGHT, and FULL JOIN- are very basic joins that everyone should know in SQL. 

In the next couple of videos, we'll go through other important join types like SELF JOIN, NATURAL JOIN, and CROSS JOIN

we'll also explore the advanced joins like LEFT ANTI JOIN, RIGHT ANTI JOIN, and FULL ANTI JOIN.

While the basic concept of combining tables is relatively simple to grasp, becoming proficient in joins depends on understanding which type of join to use in different scenarios to achieve the exact results you need. This is a crucial topic for SQL interviews, as well as for your daily work if your job involves SQL.

Let's start with the default and the most basic join, called Inner join

INNER JOIN: This is arguably the most common and intuitive join. An INNER JOIN returns only the rows where there's a match in both tables based on your specified join condition. Think of it as finding the common ground between two datasets.

Let's first understand the data -  Imagine we have a table called **Products** which stores information about the items or products we sell, and another table called **Categories** which tells us what category each product belongs to.

The products table has 6 products, and they have the corresponding category_id for those products.
The categories table has 5 different categories, If we look at the category_id in the products table, the category id's are 4, 2, 1, 3 and 7 - and in the categories table, the categories are 1-5

So from the products table, the category 7 is not present in the categories table and the category 5 from the categories table doesn't have any product in the products table. Let's keep this in mind throughout the rest of the video.

If we do an inner join between these tables, we get all the columns from the first table and then all the columns from the second table. Our join key is going to be the category_id(which should be present in both the tables), the category id for the first row, which is 4 in this case will be looked upon in the second table and if there is a match found then the rows from the first table and the second table will be merged together forming a full joined row that has all the columns from the first table and corresponding matching row in the second table

Then similar lookup for the second row will be performed and the rows will be merged similar to the first row , and same happens for the 3rd and the forth row

Now when at the fifth row, the category_id is 7 and is only present in products table and not present in the categories table .. in this case as this is an inner join nothing will be done for the 5th row, i.e., the fifth row will not be included in the join result.. similarly for the 6th row as well

Now moving to the categories table, the category id 1,2,3,4 are already part of the joined rows and the last row which is category_id 5 is not part of the result because there is no matching entry for category 5 in the products table. and this is exactly how the inner join is going to work in SQL. Only the matching records based on the joining key will be part of the joines result

Now let's replicate all of this in a real database.


let's first create two simple tables and get some good understanding of what data we have in those 2 tables.

I will be attaching the link to all the queries I am using in this video in the video description.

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
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category_id INTEGER REFERENCES categories(category_id)
);

-- Insert sample data into Categories
INSERT INTO categories (category_id, category_name, is_active_category) VALUES
(1, 'Accessories', TRUE),
(2, 'Laptops', TRUE),
(3, 'Wearables', TRUE),
(4, 'Mobile', TRUE),
(5, 'Entertainment', FALSE);

-- Insert sample data into Products
INSERT INTO products (product_id, product_name, price, stock_quantity, created_at, category_id) VALUES
(1, 'iPhone 15', 1200.00, 50, '2023-01-15', 4),
(2, 'MacBookPro 16', 25.00, 200, '2023-02-01', 2),
(3, 'AirPods Pro 3rd Gen', 75.00, 150, '2023-02-10', 1),
(4, 'Apple Watch Series 9', 300.00, 80, '2023-03-01', 3),
(5, 'Apple AirTag', 800.00, 120, '2023-04-05', 7),
(6, 'Apple HomePod', 450.00, 70, '2023-05-20', 7);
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
