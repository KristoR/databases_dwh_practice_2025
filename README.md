# Data Warehousing practice session (Databases LTAT.02.021)

## Walkthrough 

This practice session shows an example of how OLTP and OLAP databases differ in terms of performance. 

The practice session setup is on Docker, but you are welcome to spin up the databases in any other way you would like.


### 1) Setup 

Create a `.env` file with the following parameters:  
``` 
OLTP_PASSWORD=example_password_for_oltp_db
OLAP_PASSWORD=example_password_for_olap_db
``` 

Spin up the databases using `docker compose up -d` 

### 2) DDL

Run the scripts in `./scripts` folder: 
`oltp_tables.sql` in the OLTP database
`olap_tables.sql` in the OLAP database

### 3) DML 

Insert data into the tables based on the following scripts:
`oltp_insert.sql` in the OLTP database
`olap_insert.sql` in the OLAP database

Note: you can readjust the amount of data. Currently, there are 100K rows created.

### 4) Run analytics analysis

You can run the analytics scripts to compare the execution times:
`oltp_analytics.sql` in the OLTP database
`olap_analytics.sql` in the OLAP database


### Results

You can observe the estimated execution time and compare OLTP vs OLAP. 
For example, on my machine OLTP shows `Execution Time: 3249.856 ms` while OLAP shows `Execution Time: 104.678 ms`. That's a 32x difference. 

Reasons for this: 

1) Data modelling

While this is a simple toy example, you can observe that there are typically fewer joins in OLAP (star schema) than traditional OLTP (3NF). 

OLTP: Had to join three tables: orders (100K rows) -> order_items (100K rows) -> products (4 rows). The join between the two 100k-row tables makes it slower.

OLAP: Only had to join two tables: fact_sales (100K rows) -> dim_product (4 rows). Joining a large table to a tiny one is extremely fast. Dimension tables are generally small. 

2) Pre-Calculation:

OLTP: Had to calculate the sales amount for every single row it processed (SUM(oi.quantity * p.unit_price)). This is a computation "on-the-fly."

OLAP: The total_amount was already calculated when the data was loaded. The query only had to SUM() the existing values, which is just simple addition. This is generally handled during the ETL processes for data warehousing.

3) Time-Series Partitioning (TimescaleDB):

OLTP: To find data from the "past year," Postgres had to scan a large index on the order_date column of the 100K-row orders table.

OLAP: Because fact_sales is a hypertable, TimescaleDB has physically partitioned the data into "chunks" (e.g., one chunk per week). When you ask for the "past year," it instantly knows which chunks to read and completely ignores all the data from older chunks. This reduces the amount of data it scans by an enormous amount.

4) Column-store vs row-store

Column-stores are generally much faster for aggregation than row-stores.