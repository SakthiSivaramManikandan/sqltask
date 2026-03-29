-- ===============================
-- 1. CREATE DATABASE
-- ===============================
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- ===============================
-- 2. CREATE TABLES
-- ===============================

-- Table: customers
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    address VARCHAR(255)
);

-- Table: products
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description VARCHAR(255)
);

-- Table: orders
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ===============================
-- 3. INSERT SAMPLE DATA
-- ===============================

-- Customers
INSERT INTO customers (name, email, address) VALUES
('Alice Smith', 'alice@example.com', '123 Main St'),
('Bob Johnson', 'bob@example.com', '456 Oak Ave'),
('Charlie Brown', 'charlie@example.com', '789 Pine Rd');

-- Products
INSERT INTO products (name, price, description) VALUES
('Product A', 25.00, 'Description A'),
('Product B', 35.00, 'Description B'),
('Product C', 40.00, 'Description C'),
('Product D', 50.00, 'Description D');

-- Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, CURDATE(), 60.00),
(2, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 120.00),
(1, DATE_SUB(CURDATE(), INTERVAL 40 DAY), 200.00),
(3, CURDATE(), 75.00);

-- ===============================
-- 4. SQL QUERIES
-- ===============================

-- 4.1 Retrieve all customers who have placed an order in the last 30 days
SELECT DISTINCT c.*
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);

-- 4.2 Get the total amount of all orders placed by each customer
SELECT c.name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- 4.3 Update the price of Product C to 45.00
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- 4.4 Add a new column 'discount' to the products table
ALTER TABLE products
ADD COLUMN discount DECIMAL(5,2) DEFAULT 0;

-- 4.5 Retrieve the top 3 products with the highest price
SELECT *
FROM products
ORDER BY price DESC
LIMIT 3;

-- 4.6 Get the names of customers who have ordered Product A
-- Note: For this, we need an order_items table (normalized) or assume each order includes products
-- We'll create order_items table below

-- ===============================
-- 5. NORMALIZE DATABASE: Order Items
-- ===============================

-- Create table for order_items
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Insert sample data into order_items
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 2),  -- Alice bought 2 of Product A
(1, 2, 1),  -- Alice bought 1 of Product B
(2, 3, 3),  -- Bob bought 3 of Product C
(3, 1, 1),  -- Alice bought 1 of Product A in older order
(4, 4, 2);  -- Charlie bought 2 of Product D

-- ===============================
-- 6. Continue Queries after normalization
-- ===============================

-- 6.1 Get the names of customers who have ordered Product A
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';

-- 6.2 Join orders and customers to retrieve customer name and order date
SELECT c.name AS customer_name, o.order_date, o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- 6.3 Retrieve orders with a total amount greater than 150.00
SELECT *
FROM orders
WHERE total_amount > 150.00;

-- 6.4 Retrieve the average total of all orders
SELECT AVG(total_amount) AS avg_order_total
FROM orders;