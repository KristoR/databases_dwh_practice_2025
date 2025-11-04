EXPLAIN ANALYZE
SELECT
  -- 'time_bucket' is Timescale's high-performance version of DATE_TRUNC
  time_bucket('1 month', fs.sale_time) AS sales_month,
  dp.category,
  SUM(fs.total_amount) AS total_sales
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
WHERE fs.sale_time >= NOW() - INTERVAL '1 year'
GROUP BY 1, 2
ORDER BY 1, 2;