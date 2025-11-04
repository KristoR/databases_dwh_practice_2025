-- 1. Insert static dimensions (must be identical to OLTP)
INSERT INTO dim_product (product_key, product_name, category, unit_price) VALUES
(1, 'Laptop', 'Electronics', 1200.00),
(2, 'Coffee Maker', 'Appliances', 80.00),
(3, 'Running Shoes', 'Apparel', 110.00),
(4, 'Book - "SQL"', 'Books', 45.00);

INSERT INTO dim_customer (customer_key, customer_name, region) VALUES
(1, 'Alice', 'North'), (2, 'Bob', 'South'), (3, 'Charlie', 'East'), (4, 'David', 'West');

-- 2. Generate 100 THOUSAND fact records
-- We use the exact same logic to ensure the data is identical.
INSERT INTO fact_sales (sale_time, product_key, customer_key, quantity_sold, total_amount)
SELECT
  -- Generate a timestamp over the last 3 years
  NOW() - (random() * 365 * 3 * '1 day'::interval) AS sale_time,
  -- Pick a random product (1-4)
  (random() * 3 + 1)::INT AS product_key,
  -- Pick a random customer (1-4)
  (random() * 3 + 1)::INT AS customer_key,
  -- Pick a random quantity (1-5)
  (random() * 4 + 1)::INT AS quantity_sold,
  -- Pick a random unit price (from a small set to mimic products)
  -- In a real ETL, you'd JOIN to get the *actual* price.
  -- For this demo, we'll just approximate.
  (ARRAY[1200.00, 80.00, 110.00, 45.00])[(random() * 3 + 1)::INT] * (random() * 4 + 1)::INT AS total_amount
FROM generate_series(1, 100000);