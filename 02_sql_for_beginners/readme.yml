## SQL Course

**Table of Contents:**

1.  [Introduction and Course Overview](#1-introduction-and-course-overview)
2.  [What is SQL](#2-what-is-sql)
3.  [Why SQL?](#3-why-sql)
4.  [What is a Database](#4-what-is-a-database)
5.  [Install Postgres and pgAdmin](#5-install-postgres-and-pgadmin)
6.  [Types of SQL Commands](#6-types-of-sql-commands)
7.  [Create a new test Database](#7-create-a-new-test-database)
8.  [Drop Database](#8-drop-database)
9.  [Create Database bamazon](#9-create-database-bamazon)
10. [Creating Table - Products](#10-creating-table---products)
11. [Load Data](#11-load-data)
12. [Add Column to Table](#12-add-column-to-table)
13. [Read Data](#13-read-data)
14. [LIMIT](#14-limit)
15. [Order By Clause](#15-order-by-clause)
16. [Aggregate Functions](#16-aggregate-functions)
17. [Group By Clause](#17-group-by-clause)
18. [Having](#18-having)
19. [SQL Order of Execution](#19-SQL-Order-of-Execution)
20. [Modify Data](#20-modify-data)
21. [Modify Table](#21-modify-table)
22. [Remove Data](#22-remove-data)
23. [Remove / Drop Table](#23-remove--drop-table)

---

### 1. Introduction and Course Overview

Hello everyone

My name is Dinesh

In this video, I am going to teach you everything you need to know to get started with SQL.

I am going to assume that you are completely new to SQL other than knowing it’s a computer language that’s used to query data that’s present in a database.

This video is going to cover everything that you need to know about SQL in order to do about 90% of the stuff that you'll ever need to do with SQL.

It's going to be a long video because I have quite a bit to cover. I'm going to start by talking about what SQL is and why it's important for you. Then, for the majority of this video, I'm going to go over everything that you need to know about SQL - all of the syntax, all of the language, and everything that you're going to use when you're using SQL in your day-to-day life.

This is going to be the beginner course where we will start from the most important and very basic concepts of SQL which I believe are required to get started with SQL and get comfortable writing the queries on your own.

SQL is very simple to understand, use, and learn. But the complex part of it is the different things you can do with it. That makes it difficult and hard to master.

That's why I've included a list of exercises in the description. I have a GitHub repo that'll have a bunch of exercises with their solutions and the results so that you can work through those exercises after watching this video to get a better understanding of how SQL works and how to use it.

Also, I'm going to be creating additional videos relating to topics that are more difficult to understand as we go through this. So in the coming weeks and months, I'm going to have additional videos going over the advanced topics of SQL. 
Let me know in the comments down below if any topic is confusing from this video so that I can make sure to dedicate extra time and create a video to make those easier to understand for you. So without any further ado, let's get started.

---

### 2. What is SQL

We first need to talk about what SQL is and it is luckily fairly straightforward. SQL, which stands for Structured Query Language, is essentially just a language that's designed for interacting with relational databases.

It's used to perform CRUD operations. CRUD stands for creating, reading, updating, and deleting data from databases.

* C - Create
* R - Read
* U - Update
* D - Delete

And pretty much any relational database management system will use SQL as the baseline for how it accesses its data for performing CRUD operations. So essentially when you learn SQL, you're able to interact with pretty much any relational database management system using your SQL knowledge.

---

### 3. Why SQL?

Among numerous programming languages available like python, java, scala ruby, go, rust - SQL is one of the programming languages that is used to interact with relational databases 

Writing SQL is one of the important skill for data engineers, data analysts, data scientists and software engineers as they will be interacting with databases for various usecases.

---

### 4. What is a Database

Let's quickly recap what a database is. Essentially, a database is just a collection of data separated out into different tables and these tables are individual models of data. So you may have a customer table, you may have a products table, you may have an orders table, and all these tables will be linking to each other in order to create connections between the different data.

Is it confusing? Let me open a spreadsheet to explain this better. 

[gsheet for understanding tables](https://docs.google.com/spreadsheets/d/1YV0sUKVuiemOAhE1Zhu478N4n0l7gTIvP4bxRIp2pTU/edit?gid=297851403#gid=297851403)

This spreadsheet has multiple sheets. The first one is products. This is a pretty simple database. When you are ordering something in any e-commerce application, there will be products with product_name, category, stock availability, and many more details about a product. If you have worked with excel files or spreadsheets before, the spreadsheets or excel files will have multiple sheets, every sheet will have a tabular data - when I say tabular data, it means rows and columns. So A, B, C, D ... are all columns and the rows 1, 2, 3, 4 ..(or the individual entries) are called rows. Our database is exactly like this, it has a tabular data structure where 1 table means 1 sheet - products is one table, customers is another table ...... So there are total 1,2,3,4.. tables. If you look at the database here - This is how a database looks like, with database and tables - If you look at these records, they look exactly like the records we see in the spreadsheet.

This database I am showing here is just for you to understand what a database is. Going forward in this video, we are going to create all of those tables in the database and load data into them.

Let's look at this spreadsheet or excel sheet - we have multiple tabs in this sheet, the entire sheet can be considered as a database and a single tab is considered as a table in a database.

I have created another video talking more about databases and the link to the video in the description.

---

### 5. Install Postgres and pgAdmin

I will be using the Postgres database throughout this course and pgAdmin for writing and editing my SQL queries. If you already have Postgres and pgAdmin, you may skip this section of the video and go to the next section. If you don't have Postgres and pgAdmin - #ToDo: Explain the process 

---

### 6. Types of SQL Commands

Let's first discuss about the types of SQL commands, all the SQL commands we write, There wouldbe 100's and 1000's of queries we write and all of them are broadly classified into the 5 categories. I will explain this in theory and we will be exploring all the queries in detail and practice as we progress through the course

DDL - Data Definition Language
* DDL commands are all about defining the structure of your database. They're used to create, modify, or delete database objects like tables, indexes, and views.
* Commands like `CREATE TABLE.., ALTER TABLE..., DROP TABLE...` will come under DDL
  
DML - Data Manipulation Language
* DML commands are used to manipulate the data within your database tables. This includes inserting, updating, and deleting records
* Commands like `INSERT INTO..., UPDATE..., DELETE...` will come under DML
  
DQL - Data Query Language
* DQL commands are used to retrieve data from the database. The most common DQL command is `SELECT`.
 DCL - Data Control Language
* DCL commands are used to control access to the database. They grant or revoke permissions to users
* Commands like `GRANT.., REVOKE...` will come under DCL commands
  
TCL - Transaction Control Language
* TCL commands are used to manage transactions within the database. Transactions are a sequence of operations that are treated as a single unit
* `BEGIN TRANSACTION, COMMIT and ROLLBACK` are TCL commands

Each of these types plays a vital role in managing and manipulating your database. We'll explore these in more detail as we progress through the course.

---

### 7. Create a new test Database

We need to create a database first before creating tables and loading data, because we don't actually have any databases in our server that we've created yet 

To begin with, let's create a database called test, for that you need to write `CREATE DATABASE` command and the command would be `CREATE DATABASE` followed by the name of the database, which is `test` in this case.

`CREATE DATABASE test;`

And then inside pgadmin there are two different ways that you can run a command 

There's this run icon on the top here that just executes absolutely everything inside of this file 
over here or it'll execute whatever you highlight so if you want to just execute a few commands you can highlight them and then click this run  in order to execute them 

or there's the second option which is this run with the number 1 and then I'll just execute whatever statement your cursor is inside of

so if we just click on this icon right here we'll create a database called test and you can notice the output here stating that the database test is created, you may now refresh your databases and see the new database that is already created. if we open that up you see that we have an empty test database with no tables or anything else inside of it 

For running any queries in this database, you need to open a worksheet or an editor for this database and write queries

and that's exactly what we want since we created database to use that database for storing our database obkects or tables

---

### 8. Drop Database

but since we're not creating a database called test we actually want our database to be about something else let's remove this database

To do that we're going to use the drop database command and then we just put the name of the database

If we run that statement you see that over here on the left our test database has been removed and if you refresh it you see it won't pop back up and that's because we've dropped that database all of the tables inside of it and all of the data inside of it 

And now this is something that you are almost never going to use because dropping a database deletes all of the data inside of that database and once you have your data in your database you almost never want to completely destroy it so this is a command that you'll almost never use but it's good to know that it exists in case you accidentally create a database that you don't actually want.

---

### 9. Create Database bamazon 

Now create the actual database that we want which is going to be for a online e-commerce company - I will call it as bamazon 

so create database put the name of our database which is going to be bamazon in here and if we run that and refresh down here you now see that we have a panda database and we can start adding tables to this database and start adding data into those tables 

- now in order to run our sequel queries in the newly created database, right click on the database and create a new script against that new database

you see that on the top here in pgadmin which tells us that we are now using that bamazon database so when we run commands such as creating tables or adding data it'll add it and create it on the bamazon database 

---

### 10. creating table - products

Now we can work on creating our first table, this is going to be done in a very similar fashion to how create database was done but instead of using database we're just going to use create table and then the name of the table that we want to create 

As I mentioned earlier tables have columns inside of them that represent the different properties of the object that it's representing so when we create our table we need to tell it what columns we want to create with so we create parentheses and inside of these parentheses we're going to put the different columns that we want for our table

Let us create a table named products and I will add a column called product_name and then we need to give that column a type because our database needs to know what type of data it's storing 

For example is it going to be a text or an integer or a date or a floating-point number, we need to tell our database what type of data that holds. so in our case we'll be storing a text value let's just use text and again since this is a keyword I like to keep it all uppercase in order to distinguish it from my column names and table names 

and we don't need to end any of this with a semicolon because all of this three lines right here is a single sequel command so we just want to put the semicolon at the end of that command and this inside of here is not actually the end so we don't want to end it with a semicolon

```sql
CREATE TABLE products (
    product_name TEXT
)
```

So now if we put our cursor inside of this command click to execute it and refresh our schema over here on the left you'll see that we now have a little drop down by our tables and we have the products table and inside of that table we have our product_name column which is a type of TEXT 

While TEXT offers unlimited length for product names, for situations where we anticipate a maximum length, we'll use VARCHAR with a specified length limit like VARCHAR(n). Basically VARCHAR will also allows us to store data in text format, but the maximum length of the text will be the number specified inside VARCHAR keyword, for example VARCHAR(25) will store TEXT of max length 25

Now let's drop this table products with single column and create a full table with same name products with all required columns. For products table, we need product_id, product_name, description, price of the product and stock_quantity. multiple columns can be provided using comma(,) in the query

```sql

DROP TABLE products;

CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE
);

```

So finally we have created the table called products

---

### 11. Load Data

* `insert into products values (), ();`
* `insert into products(<col1>, <col2>, <col3>, <col4>) values (), ();`

---

### 12. Add column to table

Let's say we want to add another column to our table the we forgot to add it in the beginning and we don't want to go back and change this create table because we already have data in there and if we recreate the table we're going to lose that data 

so we have a command called alter table which will allow us to change properties of our table after we create it 

so we just type an alter table and then the name of the table that we want to alter from in our example it's going to be the proucts table and then we tell it what we want to do 

so we're going to tell it we want to add and we want to add a column so we're gonna put the column name here we're just gonna call it category and then we say what type we want that column to be and in our case we're going to use a varchar and we'll just say 255 is the maximum length that our string will be 

so this will create a TEXT column with a max length of 255 that is going to be named category and then we'll end that with a semicolon 

and you'll notice that I've created a line break in here I added this on to another line and sequel actually doesn't care about line breaks in the statement it just reads it until it sees this semicolon 

so I could put as many line breaks in here as I wanted to and it would still work just fine even if I had it on multiple lines or all on one line 

so now if we run that refresh our schema you'll see that we now have that category added to our columns of our products table


```sql
ALTER TABLE products ADD COLUMN category VARCHAR(50);
```

---

### 13. Read Data:

Now that we have creates table and loaded some data into it, Let's see how we read data from the table and various ways to read the data from the table

The first one is reading all the rows and all columns from the table

The query is going to be `select * from products;`

In SQL, * stands for all

* `select * from products;` --(fetch all columns and all rows from table)
* `select name from products;` --(fetch only selected columns)
* `select * from products where price > 4000;` --(selected rows and all columns)
* `select name from products where prics > 4000;` --(selected rows and selected columns)
* `select name as product_name from products;` --(alias column name)
* `select p.name as product_name from products p;` --(give alias to table)
* `select name from products where to_char(release_date, 'yyyy') = '2023';` --(fetch name of products released in 2023)
* `select name from products where extract(year from release_date) = '2023';`

---

### 14. LIMIT

When working with large datasets, you often don't need to see every single row. You might want to preview a few records, sample the data. That's where the LIMIT clause comes in.

The LIMIT clause allows you to restrict the number of rows returned by a SELECT statement. It's incredibly useful for performance and usability.

Let's say we have thousands of products, but we just want to see the first few to get an idea of what's in the table. We can use the LIMIT clause to do this.

So, after our SELECT statement, we can add LIMIT followed by a number. This number tells SQL how many rows we want to retrieve.

* `SELECT * FROM products LIMIT 5;` -- Returns the first 5 rows from the products table.
* `SELECT name, price FROM products LIMIT 10;` -- Returns the names and prices of the first 10 products.

---

### 15. Order By Clause

Now, let's talk about how to sort the data that we retrieve. 
Often, you'll want to present your query results in a specific order. The ORDER BY clause allows you to sort the rows returned by a SELECT statement based on one or more columns.

 For example, if we want to see our products sorted by price, we can use ORDER BY price.

 * `SELECT * FROM products ORDER BY price;`  --sorted by the price, from the lowest to the highest.

 By default, ORDER BY sorts in ascending order, meaning from smallest to largest or A to Z. But what if we want to sort in the opposite direction? We can use the DESC keyword, which stands for descending.
 
 * `SELECT * FROM products ORDER BY price DESC;`  --products sorted from the highest price to the lowest.
 
---

### 16. Aggregate Functions

Now, let's talk about aggregate functions. These are incredibly useful for summarizing data and getting quick insights from your tables.
Imagine you want to know how many products you have in your inventory, or what the average price of your products is. That's where aggregate functions come in.
The most common aggregate functions are:

COUNT(): This function counts the number of rows. If you use COUNT(*), it counts all rows. If you use COUNT(column_name), it counts the number of non-null values in that column.
SUM(): This function adds up all the numeric values in a column.
AVG(): This function calculates the average of the numeric values in a column.
MIN(): This function finds the smallest value in a column.
MAX(): This function finds the largest value in a column.

Let's look at some examples. If we want to know the total number of products, we can use `SELECT COUNT(*) FROM products;`. This will give us a single number representing the total count.
* `select count(*) from products;` --(get total no of products)

To find the average price, we can use `SELECT AVG(price) FROM products;`. This will calculate the average price of all the products in our table.
* `select avg(price) from products;` --(get the average and total price of all products)

We can also combine multiple aggregate functions in a single query. For example, `SELECT COUNT(*), AVG(price), MAX(price) FROM products;` will give us the total count, the average price, and the maximum price, all in one result.
* `SELECT COUNT(*), AVG(price), MAX(price) FROM products;` --(get the count, average and max price of all products)

---

### 17. Group By Clause
Imagine you want to know the average price of products in each category, or how many products you have in each category. Simply using aggregate functions on the entire table won't give you that level of detail. That's where GROUP BY comes in.

The GROUP BY clause allows you to group rows that have the same values in specified columns. Then, you can apply aggregate functions to each of those groups.

For example, if we want to count the number of products in each category, we can use `SELECT category, COUNT(*) FROM products GROUP BY category;`. This query will group all the rows by category and then count the number of rows in each group.

* `SELECT category, COUNT(*) FROM products GROUP BY category;`

So, the result will show each unique category and the number of products in that category.

Another example: `SELECT category, AVG(price) FROM products GROUP BY category;`. This will calculate the average price for each category.

* `SELECT category, AVG(price) FROM products GROUP BY category;`

You can also combine GROUP BY with ORDER BY to sort the results. For instance, `SELECT category, MAX(price) FROM products GROUP BY category ORDER BY MAX(price) DESC;` will find the highest price in each category and then sort the results by the highest price in descending order.

* `SELECT category, MAX(price) FROM products GROUP BY category ORDER BY MAX(price) DESC;`

When using GROUP BY, remember that any column in the SELECT list that is not in an aggregate function must be included in the GROUP BY clause. This ensures that the results are meaningful and accurate.

---

### 18. Having

We've just seen how powerful the GROUP BY clause is for summarizing data by categories. Now, let's take it a step further and learn how to filter those grouped results.

Imagine you only want to see categories that have an average price above a certain threshold, or categories with more than a certain number of products. We can't use the WHERE clause for this, because WHERE filters individual rows before they are grouped. Instead, we use the HAVING clause.

The HAVING clause is used to filter groups based on the results of aggregate functions. It comes after the GROUP BY clause and allows you to specify conditions based on the grouped data.

For example, if we want to find categories with more than 10 products, we can use `SELECT category, COUNT(*) FROM products GROUP BY category HAVING COUNT(*) > 10;`. This query will first group the products by category, and then it will filter out any categories that have 10 or fewer products.

* `SELECT category, COUNT(*) FROM products GROUP BY category HAVING COUNT(*) > 10;`

Another example: `SELECT category, AVG(price) FROM products GROUP BY category HAVING AVG(price) > 5000;`. This will show us only the categories where the average price is greater than 5000.

* `SELECT category, AVG(price) FROM products GROUP BY category HAVING AVG(price) > 5000;`

It's crucial to understand the difference between WHERE and HAVING. WHERE filters rows before grouping, while HAVING filters groups after grouping. Also, WHERE cannot use aggregate functions in its conditions, whereas HAVING is specifically designed for that purpose.

So, if you need to filter your results based on the output of aggregate functions within grouped data, remember to use the HAVING clause.

---

### 19. SQL Order of Execution

When you write a SQL query, the database doesn't execute the clauses in the order they appear in the query. Instead, it follows a specific logical order of operations. Understanding this order is essential for writing efficient and accurate queries.

FROM and JOIN: The database first determines the tables involved in the query and how they are joined.
WHERE: Rows that do not meet the WHERE clause conditions are filtered out.
GROUP BY: Rows are grouped based on the specified columns.
HAVING: Groups that do not meet the HAVING clause conditions are filtered out.
SELECT: The database selects the specified columns and applies any expressions or aliases.
DISTINCT: Duplicate rows are removed.
ORDER BY: Rows are sorted based on the specified columns.
LIMIT / OFFSET / FETCH: The number of rows returned is limited or offset.

Why This Order Matters:

Filtering Logic: WHERE eliminates rows before grouping, which impacts aggregate calculations.
Aggregate Filtering: HAVING filters groups after aggregation, allowing conditions based on aggregate results.
Sorting and Limiting: ORDER BY and LIMIT are applied last, ensuring the final result set is sorted and limited as needed.

Example Scenario

```sql
SELECT category, AVG(price)
FROM products
WHERE price > 1000
GROUP BY category
HAVING AVG(price) > 5000
ORDER BY AVG(price) DESC
LIMIT 10;
```

Here's how it's executed:

FROM products: The products table is accessed.
WHERE price > 1000: Rows with price less than or equal to 1000 are removed.
GROUP BY category: The remaining rows are grouped by category.
HAVING AVG(price) > 5000: Groups with an average price of 5000 or less are removed.
SELECT category, AVG(price): The category and average price are selected.
ORDER BY AVG(price) DESC: The groups are sorted by average price in descending order.
LIMIT 10: Only the top 10 groups are returned.

---

### 20. Modify Data

Alright, so we've learned how to create tables, insert data, and retrieve information. Now, let's look at how to modify existing data in a table using the UPDATE statement.

The UPDATE statement allows us to change the values of one or more columns in a table. It's crucial for keeping our data accurate and up-to-date.

Consider you want to update the prices of some products in your inventory

* change price of iPhone 15 Pro Max to 10000
* change the price of iPhone to 1000

```sql
UPDATE products
SET price = 10000
WHERE name = 'iPhone 15 Pro Max';
```
Let's break this down:

UPDATE products: This specifies the table we want to modify, which is 'products'.
SET price = 10000: This sets the new value for the 'price' column to 10,000.
WHERE name = 'iPhone 15 Pro Max': This is the crucial part. It specifies the condition that determines which rows will be updated. In this case, we're only updating the row where the 'name' column is exactly 'iPhone 15 Pro Max'.

```sql
update products
set price = 1000
where id = 1; -- this will update wrong records

update products
set price = 1000
where name = 'iPhone 15';

update products
set price = 1000
where name like 'iPhone%'; -- this would update any name with "iPhone"
```
---

### 21. Modify Table

Now, let's see how to modify the structure of our tables using the ALTER TABLE statement. 
This is essential for making changes to your database objects after you've already created tables.

First, let's look at how to rename a table. Suppose we want to temporarily rename our 'products' table to 'products_temp'. We can do this with the following query:

* `ALTER TABLE products RENAME TO products_temp;`  -- renames the 'products' table to 'products_temp'. 

It's a simple way to change the name of your table.

If you want to change it back, or rename it again, you can use the same command, replacing the old and new names:

```sql
ALTER TABLE products_temp RENAME TO products;  --This renames 'products_temp' back to 'products'.
```

Next, let's see how to rename a column within a table. 
For example, if we want to rename the 'product_name' column to just 'name' in our 'products' table, we can use:

```sql
ALTER TABLE products RENAME COLUMN product_name TO name;  --This command renames the 'product_name' column to 'name'. It's a straightforward way to change the names of your columns.
```

Finally, let's look at how to modify the data type of a column. Suppose we want to change the data type of the 'price' column in our 'products' table to an integer. We can use:

```sql
ALTER TABLE products ALTER COLUMN price TYPE INT;  --This command changes the data type of the 'price' column to integer.
```

Important Notes:

When changing data types, be aware that you might lose data if the new data type cannot accommodate the existing data. 
For example, if you try to change a VARCHAR column containing text to an INT column, you'll likely encounter errors.
The exact syntax for altering tables can vary slightly between different database systems (like MySQL, PostgreSQL, SQL Server, etc.). 
Always refer to the documentation for your specific database.
Renaming tables or columns can affect any queries or applications that rely on the old names, so be sure to update those as well.
Use ALTER TABLE carefully and always back up your data before making significant changes.

```sql

alter table products rename to products_temp;

alter table products_temp rename to products;

alter table products rename column product_name to name;

-- modify the data type of price to integer
alter table products alter column price type int;
```

---

### 22. Remove Data

Sometimes, we need to delete specific rows or even clear an entire table. SQL provides two main commands for this: DELETE and TRUNCATE

First, let's look at the DELETE statement. This command allows us to remove specific rows from a table based on a condition.

For example, we're cleaning up our product list and want to remove any items that are no longer in stock, indicated by a 'quantity' column being zero. We can use:

```sql
-- remove from products where quantity is zero
DELETE FROM products
WHERE quantity = 0;
```
This command will delete all rows from the 'products' table where the 'price' column is quantity is zero.

For example, suppose we've decided to discontinue selling a particular model, say, the 'Old Phone Model'. We want to remove all entries for this model from our 'products' table. 
We can use the following query:

```sql
-- remove all products other than iPhone
delete from products
where name = 'Old iPhone Model';
```

If you want to delete all rows from a table, you can use the DELETE statement without a WHERE clause:

```sql
-- remove all products
delete from products;
```

This will remove every single row from the 'products' table, but it will not reset the table's structure or identity sequence.

Now, let's talk about the TRUNCATE TABLE command. This command is different from DELETE in that it removes all rows from a table and resets the table's structure.


```sql
truncate table products; -- this is a DDL command
```

When to Use Which?

Use DELETE when you need to remove specific rows based on conditions or when you need to be able to roll back the changes.
Use TRUNCATE when you need to quickly remove all rows from a table and reset its structure, especially for large tables.

---

### 23. Remove / Drop Table

Now, let's talk about how to completely remove a table from your database using the DROP TABLE command. This is a powerful command that permanently deletes a table and all its data, so it should be used with extreme caution.


```sql

drop table products;
```
This command will delete the 'products' table and all the data it contains. Once you execute this command, the table is gone, and you cannot recover it unless you have a backup of your database.

However, there's a potential issue: if the table you're trying to drop doesn't exist, the DROP TABLE command will result in an error. To prevent this, SQL provides the IF EXISTS clause.

```sql
drop table if exists products;
```

This command will check if the 'products' table exists. If it does, it will drop the table. If it doesn't exist, the command will simply do nothing and will not produce an error.

Remember, DROP TABLE is a destructive operation. Use it wisely and always back up your data before making significant changes to your database.

---
