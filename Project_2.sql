/*
==================================================================================
We'll develop a project for a "Fictional Online Retail Company". 
This project will cover creating a database, tables, and indexes, inserting data,
and writing various queries for reporting and data analysis.
==================================================================================

Project Overview: Fictional Online Retail Company
--------------------------------------
A.	Database Design
-- Database Name: OnlineRetailDB

B.	Tables:
-- Customers: Stores customer details.

-- Products: Stores product details.
-- Orders: Stores order details.
-- OrderItems: Stores details of each item in an order.
-- Categories: Stores product categories.

C.	Insert Sample Data:
	-- Populate each table with sample data.

D. Write Queries:
	-- Retrieve data (e.g., customer orders, popular products).
	-- Perform aggregations (e.g., total sales, average order value).
	-- Join tables for comprehensive reports.
	-- Use subqueries and common table expressions (CTEs).
*/

/* LET'S GET STARTED */

-- Create the database
CREATE DATABASE OnlineRetailDB;

-- -- Use the database
-- USE OnlineRetailDB;
-- Go

-- Create the Customers table
CREATE TABLE Customers (
    CustomerID SERIAL PRIMARY KEY,
	FirstName VARCHAR(50),
	LastName VARCHAR(50),
	Email VARCHAR(100),
	Phone VARCHAR(50),
	Address VARCHAR(50),
	City VARCHAR(50),
	State VARCHAR(50),
	ZipCode VARCHAR(50),
	Country VARCHAR(50),
	CreatedAt TIMESTAMP DEFAULT NOW()
	);
	
-- Create the Products table
CREATE TABLE Products (
	ProductID SERIAL PRIMARY KEY,
	ProductName VARCHAR(100),
	CategoryID INT,
	Price DECIMAL(10,2),
	Stock INT,
	CreatedAt TIMESTAMP DEFAULT NOW()
);

-- Create the Categories table
CREATE TABLE Categories(
    CategoryID SERIAL PRIMARY KEY,
	CategoryName VARCHAR(100),
	Description VARCHAR(255)
);

-- Create the Orders table
CREATE TABLE Orders (
    OrderID SERIAL PRIMARY KEY,
	CustomerID INT,
	OrderDate TIMESTAMP DEFAULT NOW(),
	TotalAmount DECIMAL(10,2),
	FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Create the OrderItems table
CREATE TABLE OrderItems (
	OrderItemID SERIAL PRIMARY KEY,
	OrderID INT,
	ProductID INT,
	Quantity INT,
	Price DECIMAL(10,2),
	FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
	FOREIGN KEY (OrderId) REFERENCES Orders(OrderID)
);

-- Insert sample data into Catrtegories table
INSERT INTO Categories (CategoryName, Description) 
VALUES 
('Electronics', 'Devices and Gadgets'),
('Clothing', 'Apparel and Accessories'),
('Books', 'Printed and Electronic Books');

-- Insert sample data into Products table
INSERT INTO Products(ProductName, CategoryID, Price, Stock)
VALUES 
('Smartphone', 1, 699.99, 50),
('Laptop', 1, 999.99, 30),
('T-shirt', 2, 19.99, 100),
('Jeans', 2, 49.99, 60),
('Fiction Novel', 3, 14.99, 200),
('Science Journal', 3, 29.99, 150);

-- Insert sample data into Customers table
INSERT INTO Customers(FirstName, LastName, Email, Phone, Address, City, State, ZipCode, Country)
VALUES 
('Sameer', 'Khanna', 'sameer.khanna@example.com', '123-456-7890', '123 Elm St.', 'Springfield', 
'IL', '62701', 'USA'),
('Jane', 'Smith', 'jane.smith@example.com', '234-567-8901', '456 Oak St.', 'Madison', 
'WI', '53703', 'USA'),
('harshad', 'patel', 'harshad.patel@example.com', '345-678-9012', '789 Dalal St.', 'Mumbai', 
'Maharashtra', '41520', 'INDIA');

-- Insert sample data into Orders table
INSERT INTO Orders(CustomerId, OrderDate, TotalAmount)
VALUES 
(1, CURRENT_TIMESTAMP, 719.98),
(2, CURRENT_TIMESTAMP, 49.99),
(3, CURRENT_TIMESTAMP, 44.98);

-- Insert sample data OrderItems table
INSERT INTO OrderItems(OrderID, ProductID, Quantity, Price)
VALUES 
(1, 1, 1, 699.99),
(1, 3, 1, 19.99),
(2, 4, 1,  49.99),
(3, 5, 1, 14.99),
(3, 6, 1, 29.99);


-- QUESTION:


--Query 1: Retrieve all orders for a specific customer
SELECT o.OrderID, o.OrderDate, o.TotalAmount, oi.ProductID, p.ProductName, oi.Quantity, oi.Price
FROM Orders o
JOIN OrderItems oi ON o.OrderId = oi.OrderID
JOIN Products p ON oi.ProductID = p.ProductID
WHERE o.CustomerID = 1;

--Query 2: Find the total sales for each product
SELECT p.ProductID, p.ProductName, SUM(oi.Quantity * oi.Price) AS TotalSales
FROM OrderItems oi
JOIN Products p 
ON oi.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalSales DESC;


--Query 3: Calculate the average order value
SELECT AVG(TotalAmount) AS AverageOrderValue FROM Orders;

--Query 4: List the top 5 customers by total spending
SELECT CustomerID, FirstName, LastName, TotalSpent, rn
FROM
(SELECT c.CustomerID, c.FirstName, c.LastName, SUM(o.TotalAmount) AS TotalSpent,
ROW_NUMBER() OVER (ORDER BY SUM(o.TotalAmount) DESC) AS rn
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerId
GROUP BY c.CustomerID, c.FirstName, c.LastName)
sub WHERE rn <= 5;

--Query 5: Retrieve the most popular product category
SELECT CategoryID, CategoryName, TotalQuantitySold, rn
FROM (
SELECT c.CategoryID, c.CategoryName, SUM(oi.Quantity) AS TotalQuantitySold,
ROW_NUMBER() OVER (ORDER BY SUM(oi.Quantity) DESC) AS rn
FROM OrderItems oi
JOIN Products p 
ON oi.ProductID = p.ProductID
JOIN Categories c
ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryID, c.CategoryName) sub
WHERE rn = 1;


----- to insert a product with zero stock
INSERT INTO Products(ProductName, CategoryID, Price, Stock)
VALUES ('Keyboard', 1, 39.99, 0);

--Query 6: List all products that are out of stock, i.e. stock = 0
SELECT * FROM Products WHERE Stock = 0;

SELECT ProductID, ProductName, Stock FROM Products WHERE Stock = 0;

-- with category name
SELECT p.ProductID, p.ProductName, c.CategoryName, p.Stock 
FROM Products p JOIN Categories c
ON p.CategoryID = c.CategoryID
WHERE Stock = 0;

--Query 7: Find customers who placed orders in the last 30 days
SELECT c.CustomerID, c.FirstName, c.LastName, c.Email, c.Phone
FROM Customers c JOIN Orders o
ON c.CustomerID = o.CustomerID
WHERE o.OrderDate >= NOW() - INTERVAL '30 days';

--Query 8: Calculate the total number of orders placed each month
SELECT 
     EXTRACT(YEAR FROM OrderDate) AS OrderYear,
	 EXTRACT(MONTH FROM OrderDate) AS OrderMonth,
	 COUNT(OrderID) AS TotalOrders
FROM Orders
GROUP BY 
    EXTRACT(YEAR FROM OrderDate),
	EXTRACT(MONTH FROM OrderDate)
ORDER BY 
     OrderYear, OrderMonth;

--Query 9: Retrieve the details of the most recent order
SELECT o.OrderID, o.OrderDate, o.TotalAmount, c.FirstName, c.LastName
FROM Orders o JOIN Customers c
ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate DESC LIMIT 1;

--Query 10: Find the average price of products in each category
-- FYR: Query 6
-- SELECT p.ProductID, p.ProductName, c.CategoryName, p.Stock 
-- FROM Products p JOIN Categories c
-- ON p.CategoryID = c.CategoryID
-- WHERE Stock = 0;
SELECT c.CategoryID, c.CategoryName, AVG(p.Price) as AveragePrice 
FROM Categories c JOIN Products p
ON c.CategoryID = p.ProductID
GROUP BY c.CategoryID, c.CategoryName;

--Query 11: List customers who have never placed an order
SELECT c.CustomerID, c.FirstName, c.LastName, c.Email, c.Phone, O.OrderID, o.TotalAmount
FROM Customers c LEFT OUTER JOIN Orders o
ON c.CustomerID = o.CustomerID
WHERE o.OrderId IS NULL;

--Query 12: Retrieve the total quantity sold for each product
SELECT p.ProductID, p.ProductName, SUM(oi.Quantity) AS TotalQuantitySold
FROM OrderItems oi JOIN Products p
ON oi.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY p.ProductName;

--Query 13: Calculate the total revenue generated from each category
SELECT c.CategoryID, c.CategoryName, SUM(oi.Quantity * oi.Price) AS TotalRevenue
FROM OrderItems oi JOIN Products p
ON oi.ProductID = p.ProductID
JOIN Categories c
ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryID, c.CategoryName
ORDER BY TotalRevenue DESC;

--Query 14: Find the highest-priced product in each category
SELECT c.CategoryID, c.CategoryName, p1.ProductID, p1.ProductName, p1.Price
FROM Categories c JOIN Products p1
ON c.CategoryID = p1.CategoryID
WHERE p1.Price = (SELECT Max(Price) FROM Products p2 WHERE p2.CategoryID = p1.CategoryID)
ORDER BY p1.Price DESC;

--Query 15: Retrieve orders with a total amount greater than a specific value (e.g., $500)
SELECT o.OrderID, c.CustomerID, c.FirstName, c.LastName, o.TotalAmount
FROM Orders o JOIN Customers c
ON o.CustomerID = c.CustomerID
WHERE o.TotalAmount >= 49.99
ORDER BY o.TotalAmount DESC;

--Query 16: List products along with the number of orders they appear in
SELECT p.ProductID, p.ProductName, COUNT(oi.OrderID) as OrderCount
FROM Products p JOIN OrderItems oi
ON p.ProductID = oi.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY OrderCount DESC;

--Query 17: Find the top 3 most frequently ordered products
SELECT p.ProductID, p.ProductName, COUNT(oi.OrderID) AS OrderCount
FROM OrderItems oi JOIN  Products p
ON oi.ProductID = p.ProductID
GROUP BY  p.ProductID, p.ProductName
ORDER BY OrderCount DESC LIMIT 3;

--Query 18: Calculate the total number of customers from each country
SELECT Country, COUNT(CustomerID) AS TotalCustomers
FROM Customers GROUP BY Country ORDER BY TotalCustomers DESC;

--Query 19: Retrieve the list of customers along with their total spending
SELECT c.CustomerID, c.FirstName, c.LastName, SUM(o.TotalAmount) AS TotalSpending
FROM Customers c JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName;


--Query 20: List orders with more than a specified number of items (e.g., 5 items)
SELECT o.OrderID, c.CustomerID, c.FirstName, c.LastName, COUNT(oi.OrderItemID) AS NumberOfItems
FROM Orders o JOIN OrderItems oi
ON o.OrderID = oi.OrderID
JOIN Customers c 
ON o.CustomerID = c.CustomerID
GROUP BY o.OrderID, c.CustomerID, c.FirstName, c.LastName
HAVING COUNT(oi.OrderItemID) >= 1
ORDER BY NumberOfItems;

/*
===========================
LOG MAINTENANCE
===========================
Let's create additional queries that involve updating, deleting, and maintaining logs of these operations 
in the OnlineRetailDB database. 

To automatically log changes in the database, you can use triggers in SQL Server. 
Triggers are special types of stored procedures that automatically execute in response 
to certain events on a table, such as INSERT, UPDATE, or DELETE.

Here’s how you can create triggers to log INSERT, UPDATE, and DELETE operations 
for the tables in the OnlineRetailDB.

We'll start by adding a table to keep logs of updates and deletions.

Step 1: Create a Log Table
Step 2: Create Triggers for Each Table
	
	A. Triggers for Products Table
		-- Trigger for INSERT on Products table
		-- Trigger for UPDATE on Products table
		-- Trigger for DELETE on Products table

	B. Triggers for Customers Table
		-- Trigger for INSERT on Customers table
		-- Trigger for UPDATE on Customers table
		-- Trigger for DELETE on Customers table
*/

-- Let's get started

-- Create a Log Table
CREATE TABLE ChangeLog (
    LogID SERIAL PRIMARY KEY,
    TableName VARCHAR(50),
    Operation VARCHAR(10),
    RecordID INT,
    ChangeDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ChangedBy VARCHAR(100)
);


-- A. Triggers for Products Table
-- Trigger for INSERT on Products table
CREATE OR REPLACE FUNCTION trg_insert_product_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Products', 'INSERT', NEW.ProductID, CURRENT_USER);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_insert_product
AFTER INSERT ON Products
FOR EACH ROW
EXECUTE FUNCTION trg_insert_product_func();

	
-- Trigger for UPDATE on Products table
CREATE OR REPLACE FUNCTION trg_update_product_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Products', 'UPDATE', NEW.ProductID, CURRENT_USER);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_product
AFTER UPDATE ON Products
FOR EACH ROW
EXECUTE FUNCTION trg_update_product_func();


-- Trigger for DELETE on Products table fired.
CREATE OR REPLACE FUNCTION trg_delete_product_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Products', 'DELETE', OLD.ProductID, CURRENT_USER);
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_delete_product
AFTER DELETE ON Products
FOR EACH ROW
EXECUTE FUNCTION trg_delete_product_func();

-- TRIGGERS FOR CUSTOMERS TABLE

-- INSERT Trigger
CREATE OR REPLACE FUNCTION trg_insert_customer_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Customers', 'INSERT', NEW.CustomerID, CURRENT_USER);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_insert_customers
AFTER INSERT ON Customers
FOR EACH ROW
EXECUTE FUNCTION trg_insert_customer_func();


INSERT INTO Products(ProductName, CategoryID, Price, Stock)
VALUES ('Spiderman Multiverse Comic', 3, 2.50, 150);

-- Display products table
SELECT * FROM Products;

-- Display ChangeLog table
SELECT * FROM ChangeLog;

-- Trigger for UPDATE on Products table
CREATE OR REPLACE FUNCTION trg_update_customer_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Customers', 'UPDATE', NEW.CustomerID, CURRENT_USER);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_customers
AFTER UPDATE ON Customers
FOR EACH ROW
EXECUTE FUNCTION trg_update_customer_func();

--  UPDATE Trigger
CREATE OR REPLACE FUNCTION trg_update_customer_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Customers', 'UPDATE', NEW.CustomerID, CURRENT_USER);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_customers
AFTER UPDATE ON Customers
FOR EACH ROW
EXECUTE FUNCTION trg_update_customer_func();

--  DELETE Trigger
CREATE OR REPLACE FUNCTION trg_delete_customer_func()
RETURNS trigger AS $$
BEGIN
    INSERT INTO ChangeLog(TableName, Operation, RecordID, ChangedBy)
    VALUES ('Customers', 'DELETE', OLD.CustomerID, CURRENT_USER);
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_delete_customers
AFTER DELETE ON Customers
FOR EACH ROW
EXECUTE FUNCTION trg_delete_customer_func();

/*
===============================
Implementing Indexes
===============================

Indexes are crucial for optimizing the performance of your SQL Server database, 
especially for read-heavy operations like SELECT queries. 

Let's create indexes for the OnlineRetailDB database to improve query performance.

A. Indexes on Categories Table
	1. Clustered Index on CategoryID: Usually created with the primary key.
*/

\c OnlineRetailDB;

-- Clustered Index on Categories Table (CategoryID)
CREATE INDEX IF NOT EXISTS idx_categories_categoryid
ON Categories(CategoryID);

/*
B. Indexes on Products Table
	1. Clustered Index on ProductID: This is usually created automatically when 
	   the primary key is defined.
	2. Non-Clustered Index on CategoryID: To speed up queries filtering by CategoryID.
	3. Non-Clustered Index on Price: To speed up queries filtering or sorting by Price.
*/

-- Drop Foreign Key Constraint from OrderItems Table - ProductID
ALTER TABLE IF EXISTS OrderItems DROP CONSTRAINT IF EXISTS FK__OrderItem__Produ__440B1D61;

-- Clustered Index on Products Table (ProductID)
CREATE INDEX IF NOT EXISTS idx_products_productid
ON Products(ProductID);

-- Non-Clustered Index on CategoryID: To speed up queries filtering by CategoryID.
CREATE INDEX IF NOT EXISTS idx_products_categoryid
ON Products(CategoryID);


-- Non-Clustered Index on Price: To speed up queries filtering or sorting by Price.
CREATE INDEX IF NOT EXISTS idx_products_price
ON Products(Price);

-- Recreate Foreign Key Constraint on OrderItems (ProductID Column)
ALTER TABLE OrderItems
    ADD CONSTRAINT fk_orderitems_products
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID);
	
/*
C. Indexes on Orders Table
	1. Clustered Index on OrderID: Usually created with the primary key.
	2. Non-Clustered Index on CustomerID: To speed up queries filtering by CustomerID.
	3. Non-Clustered Index on OrderDate: To speed up queries filtering or sorting by OrderDate.
*/

-- Drop Foreign Key Constraint from OrderItems Table - OrderID
ALTER TABLE orderitems
DROP CONSTRAINT IF EXISTS fk__orderitem__order__44ff419a;

-- Explicit index on OrderID (PK usually does this already)
CREATE INDEX IF NOT EXISTS idx_orders_orderid
ON Orders(OrderID);

-- Optionally cluster once:
-- CLUSTER Orders USING idx_orders_orderid;

-- Index on CustomerID
CREATE INDEX IF NOT EXISTS idx_orders_customerid
ON Orders(CustomerID);

-- Index on OrderDate
CREATE INDEX IF NOT EXISTS idx_orders_orderdate
ON Orders(OrderDate);

-- Recreate Foreign Key Constraint on OrderItems (OrderID Column)
ALTER TABLE IF EXISTS OrderItems
    ADD CONSTRAINT IF NOT EXISTS fk_orderitems_orders
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID);

* ===========================================================
D. Indexes on OrderItems Table
   1. Clustered Index on OrderItemID: PK normally creates an index.
   2. Index on OrderID: speed up queries by OrderID.
   3. Index on ProductID: speed up queries by ProductID.
   =========================================================== */

-- Index on OrderItemID (explicit; PK usually creates this)
CREATE INDEX IF NOT EXISTS idx_orderitems_orderitemid
ON OrderItems(OrderItemID);

-- Index on OrderID
CREATE INDEX IF NOT EXISTS idx_orderitems_orderid
ON OrderItems(OrderID);

-- Index on ProductID
CREATE INDEX IF NOT EXISTS idx_orderitems_productid
ON OrderItems(ProductID);



/* ===========================================================
E. Indexes on Customers Table
   1. Clustered Index on CustomerID: PK normally creates an index.
   2. Index on Email: speed up lookup by Email.
   3. Index on Country: speed up filtering by Country.
   =========================================================== */

-- Drop Foreign Key Constraint from Orders Table - CustomerID
ALTER TABLE IF EXISTS Orders DROP CONSTRAINT IF EXISTS FK__Orders__Customer__403A8C7D;

-- Explicit index on CustomerID (PK usually creates this)
CREATE INDEX IF NOT EXISTS idx_customers_customerid
ON Customers(CustomerID);

-- Index on Email
CREATE INDEX IF NOT EXISTS idx_customers_email
ON Customers(Email);

-- Index on Country
CREATE INDEX IF NOT EXISTS idx_customers_country
ON Customers(Country);

-- Recreate Foreign Key Constraint on Orders (CustomerID Column)
ALTER TABLE IF EXISTS Orders
    ADD CONSTRAINT IF NOT EXISTS fk_orders_customers
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID);


/*
===============================
Implementing Views
===============================

	Views are virtual tables that represent the result of a query. 
	They can simplify complex queries and enhance security by restricting access to specific data.

*/

-- View for Product Details: A view combining product details with category names.
CREATE OR REPLACE VIEW vw_productdetails AS
SELECT p.productid, p.productname, p.price, p.stock, c.categoryname
FROM products p 
INNER JOIN categories c ON p.categoryid = c.categoryid;

-- Display product details with category names using view
SELECT * FROM vw_productdetails;

-- View for Customer Orders : A view to get a summary of orders placed by each customer.
CREATE OR REPLACE VIEW vw_customerorders AS
SELECT c.customerid, c.firstname, c.lastname,
       COUNT(o.orderid) AS totalorders,
       SUM(oi.quantity * p.price) AS totalamount
FROM customers c
JOIN orders o ON c.customerid = o.customerid
JOIN orderitems oi ON o.orderid = oi.orderid
JOIN products p ON oi.productid = p.productid
GROUP BY c.customerid, c.firstname, c.lastname;

--  Display Customer Orders
SELECT * FROM vw_customerorders;


-- View for Recent Orders: A view to display orders placed in the last 30 days.
CREATE OR REPLACE VIEW vw_recentorders AS
SELECT o.orderid, o.orderdate, c.customerid,
       c.firstname, c.lastname,
       SUM(oi.quantity * oi.price) AS orderamount
FROM customers c
JOIN orders o ON c.customerid = o.customerid
JOIN orderitems oi ON o.orderid = oi.orderid
WHERE o.orderdate >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY o.orderid, o.orderdate, c.customerid, c.firstname, c.lastname;

--  Display Recent Orders
SELECT * FROM vw_recentorders;

--Query 31: Retrieve All Products with Category Names
--Using the vw_ProductDetails view to get a list of all products along with their category names.
SELECT * FROM vw_productdetails;

--Query 32: Retrieve Products within a Specific Price Range
--Using the vw_ProductDetails view to find products priced between $100 and $500.
SELECT * FROM vw_productdetails
WHERE price BETWEEN 10 AND 500;

--Query 33: Count the Number of Products in Each Category
--Using the vw_ProductDetails view to count the number of products in each category.
SELECT categoryname, COUNT(productid) AS productcount
FROM vw_productdetails
GROUP BY categoryname;


--Query 34: Retrieve Customers with More Than 1 Orders
--Using the vw_CustomerOrders view to find customers who have placed more than 1 orders.
SELECT *
FROM vw_customerorders
WHERE totalorders > 1;

--Query 35: Retrieve the Total Amount Spent by Each Customer
--Using the vw_CustomerOrders view to get the total amount spent by each customer.
SELECT customerid, firstname, lastname, totalamount
FROM vw_customerorders
ORDER BY totalamount DESC;

--Query 36: Retrieve Recent Orders Above a Certain Amount
--Using the vw_RecentOrders view to find recent orders where the total amount is greater than $1000.
SELECT *
FROM vw_recentorders
WHERE orderamount > 1000;

--Query 37: Retrieve the Latest Order for Each Customer
--Using the vw_RecentOrders view to find the latest order placed by each customer.
SELECT ro.orderid, ro.orderdate, ro.customerid,
       ro.firstname, ro.lastname, ro.orderamount
FROM vw_recentorders ro
JOIN (
    SELECT customerid, MAX(orderdate) AS latestorderdate
    FROM vw_recentorders
    GROUP BY customerid
) latest
ON ro.customerid = latest.customerid
AND ro.orderdate = latest.latestorderdate
ORDER BY ro.orderdate DESC;


--Query 38: Retrieve Products in a Specific Category
--Using the vw_ProductDetails view to get all products in a specific category, such as 'Electronics'.
SELECT *
FROM vw_productdetails
WHERE categoryname = 'Books';

--Query 39: Retrieve Total Sales for Each Category
--Using the vw_ProductDetails and vw_CustomerOrders views to calculate the total sales for each category.
SELECT pd.categoryname,
       SUM(oi.quantity * p.price) AS totalsales
FROM orderitems oi
JOIN products p ON oi.productid = p.productid
JOIN vw_productdetails pd ON p.productid = pd.productid
GROUP BY pd.categoryname
ORDER BY totalsales DESC;

--Query 40: Retrieve Customer Orders with Product Details
--Using the vw_CustomerOrders and vw_ProductDetails views to get customer orders along with the details 
-- of the products ordered.
SELECT co.customerid, co.firstname, co.lastname,
       o.orderid, o.orderdate,
       pd.productname, oi.quantity, pd.price
FROM orders o
JOIN orderitems oi ON o.orderid = oi.orderid
JOIN vw_productdetails pd ON oi.productid = pd.productid
JOIN vw_customerorders co ON o.customerid = co.customerid
ORDER BY o.orderdate DESC;


--Query 41: Retrieve Top 5 Customers by Total Spending
--Using the vw_CustomerOrders view to find the top 5 customers based on their total spending.
SELECT customerid, firstname, lastname, totalamount
FROM vw_customerorders
ORDER BY totalamount DESC
LIMIT 5;

--Query 42: Retrieve Products with Low Stock
--Using the vw_ProductDetails view to find products with stock below a certain threshold, such as 10 units.
SELECT *
FROM vw_productdetails
WHERE stock < 50;

--Query 43: Retrieve Orders Placed in the Last 7 Days
--Using the vw_RecentOrders view to find orders placed in the last 7 days.
SELECT *
FROM vw_recentorders
WHERE orderdate >= CURRENT_DATE - INTERVAL '7 days';

--Query 44: Retrieve Products Sold in the Last Month
--Using the vw_RecentOrders view to find products sold in the last month.
SELECT p.productid, p.productname,
       SUM(oi.quantity) AS totalsold
FROM vw_recentorders ro
JOIN orderitems oi ON ro.orderid = oi.orderid
JOIN products p ON oi.productid = p.productid
WHERE ro.orderdate >= CURRENT_DATE - INTERVAL '1 month'
GROUP BY p.productid, p.productname
ORDER BY totalsold DESC;

/*
=========================================================
Implementing Security / Role-Based Access Control (RBAC)
=========================================================

To manage access control in SQL Server, you'll need to use a combination of SQL Server's security features, 
such as logins, users, roles, and permissions. 

Here's a step-by-step guide on how to do this:

### Step 1: Create Logins
----------------------------------
			First, create logins at the SQL Server level. 
			Logins are used to authenticate users to the SQL Server instance.
*/
-- Create a login with SQL Server Authentication
CREATE ROLE salesuser LOGIN PASSWORD 'strongpassword';


/*
### Step 2: Create Roles
----------------------------------
			Define roles in the database that will be used to group users with similar permissions. 
			This helps simplify permission management.
*/
-- Create roles in the database
CREATE ROLE salesrole;
CREATE ROLE marketingrole;

/*
### Step 4: Assign Users to Roles
----------------------------------
			Add the users to the appropriate roles.
*/
-- Add users to roles
GRANT salesrole TO salesuser;

/*
### Step 5: Grant Permissions
----------------------------------
			Grant the necessary permissions to the roles based on the access requirements
*/
-- GRANT SELECT permission on the Customers Table to the SalesRole
GRANT SELECT ON customers TO salesrole;

-- GRANT INSERT permission on the Orders Table to the SalesRole
GRANT INSERT ON Orders TO SalesRole;

-- GRANT UPDATE permission on the Orders Table to the SalesRole
GRANT UPDATE ON Orders TO SalesRole;

-- GRANT SELECT permission on the Products Table to the SalesRole
GRANT SELECT ON products TO salesrole;


SELECT * FROM Customers;
DELETE FROM Customers;

SELECT * FROM Orders;
DELETE FROM Orders;
INSERT INTO Orders(CustomerId, OrderDate, TotalAmount)
VALUES (1, GETDATE(), 600);

SELECT * FROM Products;
DELETE FROM Products;

/*
### Step 6: Revoke Permissions (if needed)
----------------------------------
			If you need to revoke permissions, you can use the `REVOKE` statement.
*/
-- REVOKE INSERT permission on the Orders to the SalesRole
REVOKE INSERT ON orders FROM salesrole;


/* 
### Step 7: View Effective Permissions
----------------------------------
			You can view the effective permissions for a user using the query
*/

SELECT grantee, privilege_type
FROM information_schema.table_privileges
WHERE table_name = 'orders';

--  Check ALL permissions for a user
SELECT * 
FROM information_schema.role_table_grants
WHERE grantee = 'salesuser';

--  Switch user
SET ROLE salesuser;

--  SELECT from Customers
SELECT * FROM customers;

--  Insert Order
INSERT INTO orders(customerid, orderdate, totalamount)
VALUES (1, CURRENT_DATE, 600);

--  Reset back
RESET ROLE;



/*
==================
Summary
==================
	1. Create Logins: Authenticate users at the SQL Server level.
	2. Create Users: Create users in the database for the logins.
	3. Create Roles: Group users with similar permissions.
	4. Assign Users to Roles: Add users to appropriate roles.
	5. Grant Permissions: Grant necessary permissions to roles.
	6. Revoke Permissions: Revoke permissions if needed.
	7. View Effective Permissions: Check the effective permissions for users.
*/

/*
	Here are 20 different scenarios for access control in SQL Server. 
	These scenarios cover various roles and permissions that can be assigned to users 
	in the `OnlineRetailDB` database.
*/

--- Scenario 1: Read-Only Access to All Tables
CREATE ROLE readonlyrole;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonlyrole;


--- Scenario 2: Data Entry Clerk (Insert Only on Orders and OrderItems)
CREATE ROLE dataentryclerk;

GRANT INSERT ON orders TO dataentryclerk;
GRANT INSERT ON orderitems TO dataentryclerk;

--- Scenario 3: Product Manager (Full Access to Products and Categories)
CREATE ROLE productmanagerrole;

GRANT SELECT, INSERT, UPDATE, DELETE ON products TO productmanagerrole;
GRANT SELECT, INSERT, UPDATE, DELETE ON categories TO productmanagerrole;

--- Scenario 4: Order Processor (Read and Update Orders)
CREATE ROLE orderprocessorrole;

GRANT SELECT, UPDATE ON orders TO orderprocessorrole;

--- Scenario 5: Customer Support (Read Access to Customers and Orders)
CREATE ROLE customersupportrole;

GRANT SELECT ON customers TO customersupportrole;
GRANT SELECT ON orders TO customersupportrole;

--- Scenario 6: Marketing Analyst (Read Access to All Tables, No DML)
CREATE ROLE marketinganalystrole;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO marketinganalystrole;

--- Scenario 7: Sales Analyst (Read Access to Orders and OrderItems)
CREATE ROLE salesanalystrole;

GRANT SELECT ON orders TO salesanalystrole;
GRANT SELECT ON orderitems TO salesanalystrole;

--- Scenario 8: Inventory Manager (Full Access to Products)
CREATE ROLE inventorymanagerrole;

GRANT SELECT, INSERT, UPDATE, DELETE ON products TO inventorymanagerrole;

--- Scenario 9: Finance Manager (Read and Update Orders)
CREATE ROLE financemanagerrole;

GRANT SELECT, UPDATE ON orders TO financemanagerrole;

--- Scenario 10: Database Backup Operator (Backup Database)
CREATE ROLE backupoperatorrole;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO backupoperatorrole;

--- Scenario 11: Database Developer (Full Access to Schema Objects)
CREATE ROLE databasedeveloperrole;

GRANT CREATE ON DATABASE onlineretaildb TO databasedeveloperrole;
GRANT ALL PRIVILEGES ON SCHEMA public TO databasedeveloperrole;

--- Scenario 12: Restricted Read Access (Read Only Specific Columns)
CREATE ROLE restrictedreadrole;

GRANT SELECT (firstname, lastname, email)
ON customers TO restrictedreadrole;

--- Scenario 13: Reporting User (Read Access to Views Only)
CREATE ROLE reportingrole;

GRANT SELECT ON vw_productdetails TO reportingrole;
GRANT SELECT ON vw_customerorders TO reportingrole;
GRANT SELECT ON vw_recentorders TO reportingrole;

--- Scenario 14: Temporary Access (Time-Bound Access)
-- Grant access
CREATE ROLE tempaccessrole;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO tempaccessrole;

-- Later remove:
REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM tempaccessrole;

--- Scenario 15: External Auditor (Read Access with No Data Changes)
CREATE ROLE auditorrole;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO auditorrole;

REVOKE INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public FROM auditorrole;

--- Scenario 16: Application Role (Access Based on Application)
CREATE ROLE approle NOLOGIN;

GRANT SELECT, INSERT, UPDATE ON orders TO approle;

--- Scenario 17: Role-Based Access Control (RBAC) for Multiple Roles 
-- Combine roles
CREATE ROLE combinedrole;

GRANT salesrole TO combinedrole;
GRANT marketingrole TO combinedrole;

--- Scenario 18: Sensitive Data Access (Column-Level Permissions)
CREATE ROLE sensitivedatarole;

GRANT SELECT (email, phone) ON customers TO sensitivedatarole;

--- Scenario 19: Developer Role (Full Access to Development Database)
CREATE ROLE devrole;

GRANT ALL PRIVILEGES ON DATABASE onlineretaildb TO devrole;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO devrole;
GRANT ALL PRIVILEGES ON SCHEMA public TO devrole;

--- Scenario 20: Security Administrator (Manage Security Privileges)
CREATE ROLE securityadminrole;

GRANT CREATE ROLE TO securityadminrole;
GRANT ALTER SYSTEM TO securityadminrole;
