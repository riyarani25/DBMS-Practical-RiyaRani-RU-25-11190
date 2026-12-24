-- Name: Riya Rani
-- Roll Number (ERP): RU-25-11190
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF
-- Run with psql:  psql -U postgres -d dbms_lab -a -f Unit_4_Q4_2.sql

DROP SCHEMA IF EXISTS q4_2 CASCADE;
CREATE SCHEMA q4_2;
SET search_path TO q4_2;

-- Unnormalised single table (already atomic values, so it is in 1NF)
CREATE TABLE order_flat (order_id INT, order_date DATE, customer_id INT, customer_name VARCHAR(50),
  customer_city VARCHAR(50), product_id INT, product_name VARCHAR(50), unit_price NUMERIC(10,2),
  quantity INT, PRIMARY KEY (order_id, product_id));
INSERT INTO order_flat VALUES
 (1,'2026-10-01',1,'Aman','Bhopal',10,'Pen',10,5),
 (1,'2026-10-01',1,'Aman','Bhopal',11,'Notebook',60,2),
 (2,'2026-10-03',2,'Neha','Indore',10,'Pen',10,3);

-- 3NF / BCNF tables
CREATE TABLE customer (customer_id INT PRIMARY KEY, customer_name VARCHAR(50), customer_city VARCHAR(50));
CREATE TABLE product (product_id INT PRIMARY KEY, product_name VARCHAR(50), unit_price NUMERIC(10,2));
CREATE TABLE orders (order_id INT PRIMARY KEY, order_date DATE, customer_id INT REFERENCES customer);
CREATE TABLE order_item (order_id INT REFERENCES orders, product_id INT REFERENCES product, quantity INT,
  PRIMARY KEY (order_id, product_id));
INSERT INTO customer SELECT DISTINCT customer_id, customer_name, customer_city FROM order_flat;
INSERT INTO product SELECT DISTINCT product_id, product_name, unit_price FROM order_flat;
INSERT INTO orders SELECT DISTINCT order_id, order_date, customer_id FROM order_flat;
INSERT INTO order_item SELECT order_id, product_id, quantity FROM order_flat;

-- Lossless join check: both differences must return 0 rows
CREATE VIEW rebuilt AS SELECT o.order_id, o.order_date, c.customer_id, c.customer_name, c.customer_city,
  p.product_id, p.product_name, p.unit_price, i.quantity
FROM order_item i JOIN orders o USING (order_id) JOIN customer c USING (customer_id) JOIN product p USING (product_id);
SELECT * FROM rebuilt ORDER BY order_id, product_id;
SELECT * FROM order_flat EXCEPT SELECT * FROM rebuilt;
SELECT * FROM rebuilt EXCEPT SELECT * FROM order_flat;
