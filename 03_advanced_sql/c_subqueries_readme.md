[0:00] The Hook & Recap

In our previous videos in this SQL series, We covered the essential beginner to intermediate concepts, seen how to combine tables using Joins, and learned how to protect our data using Constraints.

But what happens when a standard query isn't enough? What if you need to use the result of one query to filter or calculate data in another? Today, we are going to solve that."

[0:25] The Intro

"Hi everyone, I'm Dinesh, a Data Engineer at Google. In this video, we are going to discuss one of the most important concepts for writing advanced, real-world database queries: Subqueries.

We are going to cover, what a subquery is, the three main places you can use them, and how to write them from scratch. So, Let’s jump right in.

[0:50] Section 1: What is a Subquery?
[Visual Cue: Show a simple graphic of a big box labeled "Outer Query" with a smaller box inside labeled "Inner Query"]

"Simply put, a subquery is just a query nested inside another query. You can think of it as a two-step process.

The database runs the inner query first, grabs those results, and then hands them over to the outer query to finish the job. We use subqueries when we need to compare our data against a dynamically calculated value, rather than a hard-coded number.

Let's look at the three most common places you will write subqueries: the WHERE clause, the FROM clause, and the SELECT clause."

[1:30] Section 2: The WHERE Clause Subquery (The Most Common)
[Visual Cue: Screen share of pgAdmin or your SQL editor]

The most common place you will use a subquery is in the WHERE clause. It’s perfect for filtering data based on an unknown value.

Imagine we have a Products table, and your boss asks: 'Which products are priced higher than our average product price?' >
Now, you might be wondering, 'Why don't I just run a quick query to find the average, see that it's 50 dollars, and then just type WHERE price > 50?'

Here is the reality of working with databases: they are alive. Data is constantly changing. If tomorrow someone adds a new premium product that costs a thousand dollars, 
the true average is going to shoot up. If you hardcoded the number 50 into your query, your report is now completely wrong.

Instead, we use a subquery.

[Type out the query on screen]

SQL
SELECT product_name, price 
FROM Products 
WHERE price > (
    SELECT AVG(price) 
    FROM Products
);
"Notice the parentheses. The database calculates the average price first—let's say it's fifty dollars. It then essentially replaces that entire subquery with the number 50, and returns all products where the price is greater than 50. It’s that simple."
By writing it this way, the database calculates the exact average at the precise millisecond you run the query. It essentially replaces the subquery with whatever the true average is at that moment. 
This guarantees your query is always 100% accurate, no matter how much the data changes over time.
[3:15] Section 3: The FROM Clause Subquery (Derived Tables)
[Visual Cue: Clear the previous query, start fresh]

"Next, let's look at using a subquery in the FROM clause. When you do this, the result of your subquery acts like a temporary table that you can query against. This is often called a 'Derived Table.'

This is incredibly useful when you need to perform an aggregation, and then do another aggregation on top of those results.

Let's say we want to find the maximum total sales across all our product categories."

[Type out the query on screen]

SQL
SELECT MAX(total_category_sales)
FROM (
    SELECT category_id, SUM(sales) as total_category_sales
    FROM Sales
    GROUP BY category_id
) AS category_summary;
"One strict rule here: whenever you use a subquery in the FROM clause, you must give it an alias—like category_summary here—so the outer query knows what to call this temporary table."

[5:00] Section 4: The SELECT Clause Subquery (Inline Views)
[Visual Cue: Highlight a specific column in the results pane]

"The third way is placing a subquery right inside your SELECT statement. You use this when you want to return a single, standalone value as a column right next to your regular row data.

For example, if we want to show every employee's salary right next to the average salary of the entire company, we can do this:"

[Type out the query on screen]

SQL
SELECT 
    employee_name, 
    salary, 
    (SELECT AVG(salary) FROM Employees) AS company_avg_salary
FROM Employees;
"This subquery runs independently and just attaches that single average value to every single row in our output. It is great for building quick comparison reports."

[6:45] Section 5: The Pro Tip (Correlated Subqueries vs. Normal Subqueries)
[Visual Cue: Text overlay: "Pro Tip: Correlated Subqueries"]

"Before we wrap up, I want to introduce a slightly more advanced concept you'll face in data engineering: the Correlated Subquery.

So far, the inner queries we’ve written can run completely independently of the outer query. But a correlated subquery relies on the outer query for its values. It essentially forces the subquery to execute row by row, once for every single row returned by the outer query.

While powerful, they can be very slow on large datasets, so as a best practice, always check if you can achieve the same result using a JOIN before defaulting to a correlated subquery."

[8:00] Outro & Call to Action
[Visual Cue: Switch back to full camera view]

"Subqueries completely unlock what you can do with SQL, moving you from simply reading data to actively analyzing it.

Like everything we've covered in this series, watching me do it is easy, but writing it yourself is how it actually sticks. I have updated the GitHub repo linked in the description with a new set of exercises specifically focused on subqueries. Go pull that down and test your skills.

let me know in the comments if you have any questions. I'll see you in the next one!"
