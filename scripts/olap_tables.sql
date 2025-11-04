-- This schema is "denormalized". We are willing to repeat data
-- (like product category) to make queries faster.

-- First, we must enable the TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- "Dimension" table for Products
CREATE TABLE dim_product (
  product_key INT PRIMARY KEY, -- We'll re-use the same ID as the OLTP system
  product_name VARCHAR(100),
  category VARCHAR(50),
  unit_price DECIMAL(10, 2)
);

-- "Dimension" table for Customers
CREATE TABLE dim_customer (
  customer_key INT PRIMARY KEY, -- Re-use the ID
  customer_name VARCHAR(100),
  region VARCHAR(50)
);

-- This is the "Fact" table. It only contains keys
-- to the dimensions and the "measures" (what we want to aggregate).
CREATE TABLE fact_sales (
  sale_time TIMESTAMP NOT NULL,
  product_key INT REFERENCES dim_product(product_key),
  customer_key INT REFERENCES dim_customer(customer_key),
  quantity_sold INT,
  total_amount DECIMAL(10, 2) -- This is PRE-CALCULATED
);

-- *** This is the TimescaleDB magic ***
-- We turn fact_sales into a "hypertable", partitioning it by time.
-- This makes time-based queries (like "past year") incredibly fast.
SELECT create_hypertable('fact_sales', 'sale_time');