## sql-course

Table of Contents:
1. Introduction
2. Overview of Course
3. Install postgres and pgAdmin
4. Create a new test Database
5. Drop Database and recreate bamazon database
6. what is a database - link to another video <>
7. What is a table - show data in excel / gsheets and compare with table
   https://docs.google.com/spreadsheets/d/1YV0sUKVuiemOAhE1Zhu478N4n0l7gTIvP4bxRIp2pTU/edit?gid=297851403#gid=297851403 
9. create a simple table - products
10. Load Data
    - insert into products values (), ();
    - insert into products(<col1>, <col2>, <col3>, <col4>) values (), ();
11. Read Data:
    - select * from products; --(fetch all columns and all rows from table)
    - select name from products; --(fetch only selected columns)
    - select * from products where price > 4000; --(selected rows and all columns)
    - select name from products where prics > 4000; --(selected rows and selected columns)
    - select name as product_name from products; --(alias column name)
    - select p.name as product_name from products p; --(give alias to table)
    - select name from products where to_char(release_date, 'yyyy') = '2023'; --(fetch name of products released in 2023)
    - select name from products where extract(year from release_date) = '2023';
    - select count(*) from products; --(get total no of products)
    - select avg(price) from products; --(get the average and total price of all products)
    - select avg(price) as avg_price, sum(price) as total_sum from products; --(get the average and total price of all products)
      
12. Modify Data
    - change price of iPhone 15 Pro Max to 10000
    -- change the price of iPhone to 1000

    update products
    set price = 1000
    where id = 1; -- this will update wrong records
    
    update products
    set price = 1000
    where name = 'iPhone 15';
    
    update products
    set price = 1000
    where name like 'iPhone%'; -- this would update any name with "iPhone"
  
14. Remove Data
    -- remove products costing over 1000
    delete from products
    where price > 1000;
    
    -- remove all products other than iPhone
    delete from products
    where name not like 'iPhone%';
    
    -- remove all products
    delete from products;
    
    truncate table products; -- this is a DDL command

15. Create a Backup Table
    -- create a backup table of products with same structure and data
    create table products_bkp
    as
    select * from products;
    
    -- create a empty backup table with only the structure from products table
    create table products_bkp
    as
    select * from products
    where 1=2;

16. Remove Table
    drop table products;

    drop table if exists products;
    
18. Modify Table
    alter table products_bkp rename to products; 

    alter table products rename column name to product_name;
    
    -- modify the data type of price to integer
    alter table products alter column price type int;
    
20. Primary Key Constraint
    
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
    
22. Load data with constraints & Identity column
    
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
    
24. Create Orders Dataset
