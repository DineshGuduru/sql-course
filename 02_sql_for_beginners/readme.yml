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
14. [Where Clause](#14-where-clause)
15. [LIMIT](#15-limit)
16. [Order By Clause](#16-order-by-clause)
17. [Aggregate Functions](#17-aggregate-functions)
18. [Group By Clause](#18-group-by-clause)
19. [Having](#19-having)
20. [Modify Data](#20-modify-data)
21. [Modify Table](#21-modify-table)
22. [Remove Data](#22-remove-data)
23. [Remove / Drop Table](#23-remove--drop-table)
24. [Primary Key Constraint](#24-primary-key-constraint)
25. [Load Data with Constraints & Identity Column](#25-load-data-with-constraints--identity-column)
26. [Create Orders Dataset](#26-create-orders-dataset)
27. [JOINS IN SQL](#27-joins-in-sql)
28. [UNION IN SQL](#28-union-in-sql)
29. [SUB QUERIES](#29-sub-queries)
30. [VIEWS](#30-views)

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

Also, I'm going to be creating additional videos relating to topics that are more difficult to understand as we go through this. So in the coming weeks and months, I'm going to have additional videos going over the more difficult topics of SQL. Let me know in the comments down below which topics you find the most confusing from this video so that I can make sure to dedicate extra time and videos to making those easier to understand for you. So without any further ado, let's get started.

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

* `select * from products;` --(fetch all columns and all rows from table)
* `select name from products;` --(fetch only selected columns)
* `select * from products where price > 4000;` --(selected rows and all columns)
* `select name from products where prics > 4000;` --(selected rows and selected columns)
* `select name as product_name from products;` --(alias column name)
* `select p.name as product_name from products p;` --(give alias to table)
* `select name from products where to_char(release_date, 'yyyy') = '2023';` --(fetch name of products released in 2023)
* `select name from products where extract(year from release_date) = '2023';`
* `select count(*) from products;` --(get total no of products)
* `select avg(price) from products;` --(get the average and total price of all products)
* `select avg(price) as avg_price,` sum(price) as total_sum from products; --(get the average and total price of all products)

---

### 14. Where Clause


---

### 15. LIMIT


---

### 16. Order By Clause


---

### 17. Aggregate Functions


---

### 18. Group By Clause


---

### 19. Having

---

### 20. Modify Data

Now let's look at how to modify data in a table 

* change price of iPhone 15 Pro Max to 10000
* change the price of iPhone to 1000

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
```sql

alter table products rename to products_temp;

alter table products_temp rename to products;

alter table products rename column product_name to name;

-- modify the data type of price to integer
alter table products alter column price type int;
```

---

### 22. Remove Data

```sql
-- remove products costing over 1000
delete from products
where price > 1000;

-- remove all products other than iPhone
delete from products
where name not like 'iPhone%';

-- remove all products
delete from products;

truncate table products; -- this is a DDL command
```

---

### 23. Remove / Drop Table
```sql

drop table products;

drop table if exists products;
```

---

### 24. Primary Key Constraint
```sql

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50),
    constraint pk_prd primary key(id)
);

CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50),
    CONSTRAINT products_pk PRIMARY KEY(id)
);

--create a composite primary key - primary key with multiple columns

CREATE TABLE products (
    product_id INTEGER,
    product_name VARCHAR(255),
    description VARCHAR(1000),
    price DECIMAL,
    stock_quantity INTEGER,
    created_at DATE,
    category VARCHAR(50),
    CONSTRAINT products_pk PRIMARY KEY(id,name)
);

```

---

### 25. Load data with constraints & Identity column
```sql

insert into products (id,name,price,release_date)
values(1,'iPhone 15',900,to_date('22-08-2023','dd-mm-yyyy'));
insert into products (id,name,price,release_date)
values(1,'Macbook Pro',2000,to_date('10-02-2021','dd-mm-yyyy'));
insert into products (id,name,price,release_date)
values(1,'AirPods',400,to_date('15-04-2022','dd-mm-yyyy'));

insert into products (id,name,price,release_date)
values(1,'iPhone 15',900,to_date('22-08-2023','dd-mm-yyyy'));
insert into products (id,name,price,release_date)
values(2,'Macbook Pro',2000,to_date('10-02-2021','dd-mm-yyyy'));
insert into products (id,name,price,release_date)
values(3,'AirPods',400,to_date('15-04-2022','dd-mm-yyyy'));

drop table products;
create table products
(
    id int generated always as identity primary key,
    name varchar(50) ,
    price float,
    release_date date
);
insert into products (id,name,price,release_date)
values(default,'iPhone 15',900,to_date('22-08-2023','dd-mm-yyyy'));
insert into products (id,name,price,release_date)
values(default,'Macbook Pro',2000,to_date('10-02-2021','dd-mm-yyyy'));
insert into products (id,name,price,release_date)
values(default,'AirPods',400,to_date('15-04-2022','dd-mm-yyyy'));
```
### 26. Create Orders Dataset

# Add the content for the Orders Dataset here.

### 27. JOINS IN SQL

---

### 27. UNION IN SQL

-- UNION vs UNION ALL


---

### 29. SUB QUERIES


---

### 30. VIEWS

---
