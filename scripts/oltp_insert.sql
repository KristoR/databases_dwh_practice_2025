-- This schema is "normalized" (3NF). Data is split into related tables
-- to reduce redundancy. This is great for writing/updating single records.


-- 1. Insert static dimensions
INSERT INTO products (product_name, category, unit_price) VALUES
('Laptop', 'Electronics', 1200.00),
('Coffee Maker', 'Appliances', 80.00),
('Running Shoes', 'Apparel', 110.00),
('Book - "SQL"', 'Books', 45.00);

INSERT INTO customers (customer_name, region) VALUES
('Alice', 'North'), ('Bob', 'South'), ('Charlie', 'East'), ('David', 'West');

-- 2. Generate 100 THOUSAND orders and order_items

-- Create a temporary table to hold the generated data
-- This table only exists for our current session
CREATE TEMPORARY TABLE temp_sales_data AS
SELECT
  -- Generate a unique ID for each of the 100K events
  g.id,
  -- Pick a random customer (1-4)
  (random() * 3 + 1)::INT AS cust_id,
  -- Pick a random product (1-4)
  (random() * 3 + 1)::INT AS prod_id,
  -- Pick a random quantity (1-5)
  (random() * 4 + 1)::INT AS qty,
  -- Generate a timestamp over the last 3 years
  NOW() - (random() * 365 * 3 * '1 day'::interval) AS event_time
FROM generate_series(1, 100000) AS g(id);

-- (Optional but good practice) Analyze the new temp table 
-- so the query planner knows its stats
ANALYZE temp_sales_data;

-- First, create the 100K 'orders' from the temp table
INSERT INTO orders (order_id, customer_id, order_date)
SELECT id, cust_id, event_time FROM temp_sales_data;

-- Next, create the 100K 'order_items' from the *same* temp table
INSERT INTO order_items (order_id, product_id, quantity)
SELECT id, prod_id, qty FROM temp_sales_data;

