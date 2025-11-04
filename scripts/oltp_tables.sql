-- This schema is "normalized" (3NF). Data is split into related tables
-- to reduce redundancy. This is great for writing/updating single records.

-- Stores product info
CREATE TABLE products (
  product_id SERIAL PRIMARY KEY,
  product_name VARCHAR(100),
  category VARCHAR(50),
  unit_price DECIMAL(10, 2)
);

-- Stores customer info
CREATE TABLE customers (
  customer_id SERIAL PRIMARY KEY,
  customer_name VARCHAR(100),
  region VARCHAR(50)
);

-- Stores the "header" for an order
CREATE TABLE orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  order_date TIMESTAMP
);

-- Stores the "line items" for an order
-- This is the "many-to-many" table between orders and products
CREATE TABLE order_items (
  order_item_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  product_id INT REFERENCES products(product_id),
  quantity INT
);

-- Create indexes to speed up JOINS (critical for 3NF)
CREATE INDEX ON orders (order_date);
CREATE INDEX ON order_items (order_id);
CREATE INDEX ON order_items (product_id);