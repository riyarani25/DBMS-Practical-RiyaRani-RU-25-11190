-- Name: Riya Rani
-- Roll Number (ERP): RU-25-11190
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries and Aggregates
-- Run with psql:  psql -U postgres -d dbms_lab -a -f Unit_3_Q3_2.sql

DROP SCHEMA IF EXISTS q3_2 CASCADE;
CREATE SCHEMA q3_2;
SET search_path TO q3_2;

CREATE TABLE customer (customer_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL);
CREATE TABLE product (product_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, category VARCHAR(30) NOT NULL, price NUMERIC(10,2) CHECK (price > 0));
CREATE TABLE orders (order_id INT PRIMARY KEY, customer_id INT NOT NULL REFERENCES customer, order_date DATE NOT NULL);
CREATE TABLE order_item (order_id INT REFERENCES orders, product_id INT REFERENCES product,
  quantity INT CHECK (quantity > 0), unit_price NUMERIC(10,2) NOT NULL, PRIMARY KEY (order_id, product_id));

INSERT INTO customer VALUES (1,'Aman'),(2,'Neha'),(3,'Ravi'),(4,'Sana');
INSERT INTO product VALUES (1,'Laptop','Electronics',45000),(2,'Mouse','Electronics',500),
 (3,'Notebook','Stationery',60),(4,'Pen','Stationery',10),(5,'Chair','Furniture',2500);
INSERT INTO orders VALUES (1,1,'2026-09-05'),(2,2,'2026-09-18'),(3,1,'2026-10-02'),(4,3,'2026-11-11');
INSERT INTO order_item VALUES (1,1,1,45000),(1,2,2,500),(2,3,10,60),(3,5,2,2500),(4,2,1,500),(4,3,5,60);

-- 1. Customer-wise order totals (LEFT JOIN keeps customers with no orders)
SELECT c.name, COALESCE(SUM(oi.quantity*oi.unit_price),0) AS total
FROM customer c LEFT JOIN orders o USING (customer_id) LEFT JOIN order_item oi USING (order_id)
GROUP BY c.customer_id, c.name ORDER BY total DESC;
-- 2. Products never ordered (correlated subquery)
SELECT p.name FROM product p WHERE NOT EXISTS (SELECT 1 FROM order_item oi WHERE oi.product_id = p.product_id);
-- 3. Highest-value order (subquery)
SELECT order_id, SUM(quantity*unit_price) AS value FROM order_item GROUP BY order_id
HAVING SUM(quantity*unit_price) >= ALL (SELECT SUM(quantity*unit_price) FROM order_item GROUP BY order_id);
-- 4. Monthly revenue
SELECT to_char(o.order_date,'YYYY-MM') AS month, SUM(oi.quantity*oi.unit_price) AS revenue
FROM orders o INNER JOIN order_item oi USING (order_id) GROUP BY 1 ORDER BY 1;
-- 5. Category-wise sales above 1000 (HAVING)
SELECT p.category, SUM(oi.quantity*oi.unit_price) AS sales FROM product p
INNER JOIN order_item oi USING (product_id) GROUP BY p.category
HAVING SUM(oi.quantity*oi.unit_price) > 1000 ORDER BY sales DESC;
-- 6. Customers spending above the average of ordering customers
SELECT c.name, SUM(oi.quantity*oi.unit_price) AS total
FROM customer c JOIN orders o USING (customer_id) JOIN order_item oi USING (order_id)
GROUP BY c.customer_id, c.name
HAVING SUM(oi.quantity*oi.unit_price) > (SELECT AVG(t) FROM
  (SELECT SUM(i.quantity*i.unit_price) AS t FROM orders x JOIN order_item i USING (order_id) GROUP BY x.customer_id) s);
