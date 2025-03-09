## sql-course

Table of Contents:

1.  [Introduction and Course Overview](#1-introduction-and-course-overview)
2.  [What is SQL](#2-what-is-sql)
3.  [What is a Database](#3-what-is-a-database)
4.  [Install postgres and pgAdmin](#5-install-postgres-and-pgadmin)
5.  [Create a new test Database](#6-create-a-new-test-database)
6.  [Drop Database and recreate bamazon database](#7-drop-database-and-recreate-bamazon-database)
7.  [what is a database - link to another video](#8-what-is-a-database---link-to-another-video-)
8.  [What is a table - show data in excel / gsheets and compare with table](#9-what-is-a-table---show-data-in-excel--gsheets-and-compare-with-table)
9.  [create a simple table - products](#10-create-a-simple-table---products)
10. [Load Data](#11-load-data)
11. [Read Data](#12-read-data)
12. [Modify Data](#13-modify-data)
13. [Remove Data](#14-remove-data)
14. [Create a Backup Table](#15-create-a-backup-table)
15. [Remove Table](#16-remove-table)
16. [Modify Table](#18-modify-table)
17. [Primary Key Constraint](#20-primary-key-constraint)
18. [Load data with constraints & Identity column](#22-load-data-with-constraints--identity-column)
19. [Create Orders Dataset](#24-create-orders-dataset)

---

### 1. Introduction and Course Overview

Hello everyone

My name is Dinesh

In this video, I am going to teach you everything you need to know to get started with SQL.

I am going to assume that you are completely new to SQL other than knowing it’s a computer language that’s used to query data that’s present in a database.

This video is going to cover everything that you need to know about SQL in order to do about 95% of the stuff that you'll ever need to do with SQL.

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

And pretty much any relational database management system will use SQL as the baseline for how it accesses its data for creating, reading, updating, and deleting. So essentially when you learn SQL, you're able to interact with pretty much any relational database management system using your SQL knowledge.

---

### 3. What is a Database

Let's quickly recap what a database is. Essentially, a database is just a collection of data separated out into different tables and these tables are individual models of data. So you may have a customer table, you may have a products table, you may have an orders table, and all these tables will be linking to each other in order to create connections between the different data.

Is it confusing? Let me open a spreadsheet to explain this better. This spreadsheet has multiple sheets. The first one is products. This is a pretty simple database. When you are ordering something in any e-commerce application, there will be products with product\_name, category, stock availability, and many more details about a product. If you have worked with excel files or spreadsheets before, the spreadsheets or excel files will have multiple sheets, every sheet will have a tabular data - when I say tabular data, it means rows and columns. So A, B, C, D ... are all columns and the rows 1, 2, 3, 4 ..(or the individual entries) are called rows. Our database is exactly like this, it has a tabular data structure where 1 table means 1 sheet - products is one table, customers is another table ...... So there are total 1,2,3,4.. tables. If you look at the database here - This is how a database looks like, with database and tables - If you look at these records, they look exactly like the records we see in the spreadsheet.

This database I am showing here is just for you to understand what a database is. Going forward in this video, we are going to create all of those tables in the database and load data into them.

Let's look at this spreadsheet or excel sheet - we have multiple tabs in this sheet, the entire sheet can be considered as a database and a single tab is considered as a table in a database.

If you want to understand databases completely, I have attached the link to the video in the description.

---

### 5. Install postgres and pgAdmin

I will be using the Postgres database throughout this course and pgAdmin for writing and editing my SQL queries. If you already have Postgres and pgAdmin, you may skip this section of the video and go to the next section. If you don't have Postgres and pgAdmin - # Explain the process #ToDo: Create a separate video that can be attached to this video as well

---

### 6. Create a new test Database

---

### 7. Drop Database and recreate bamazon database

---

### 8. what is a database - link to another video <>

---

### 9. What is a table - show data in excel / gsheets and compare with table

[https://docs.google.com/spreadsheets/d/1YV0sUKVuiemOAhE1Zhu478N4n0l7gTIvP4bxRIp2pTU/edit?gid=297851403#gid=297851403](https://docs.google.com/spreadsheets/d/1YV0sUKVuiemOAhE1Zhu478N4n0l7gTIvP4bxRIp2pTU/edit?gid=297851403#gid=297851403)

---

### 10. create a simple table - products

---

### 11. Load Data

* `insert into products values (), ();`
* `insert into products(<col1>, <col2>, <col3>, <col4>) values (), ();`

---

### 12. Read Data:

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

### 13. Modify Data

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
### 14. Remove Data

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

### 15. Create a Backup Table
```

-- create a backup table of products with same structure and data
create table products_bkp
as
select * from products;

-- create a empty backup table with only the structure from products table
create table products_bkp
as
select * from products
where 1=2;
```
### 16. Remove Table
```sql

drop table products;

drop table if exists products;
```
### 18. Modify Table
```sql

alter table products_bkp rename to products;

alter table products rename column name to product_name;

-- modify the data type of price to integer
alter table products alter column price type int;
```
### 20. Primary Key Constraint
```sql

create table products
(
    id int primary key,
    name varchar(50),
    price float,
    release_date date
);

create table products
(
    id int,
    name varchar(50),
    price float,
    release_date date,
    constraint pk_prd primary key(id)
);

create table products
(
    id int,
    name varchar(50),
    price float,
    release_date date,
    constraint pk_prd primary key(id,name)
    /* allows to create a primary key with multiple columns
     (also referred to as composite primary key) */
);
```
### 22. Load data with constraints & Identity column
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
### 24. Create Orders Dataset

# Add the content for the Orders Dataset here.
