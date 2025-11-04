EXPLAIN ANALYZE
SELECT
  DATE_TRUNC('month', o.order_date) AS sales_month,
  p.category,
  SUM(oi.quantity * p.unit_price) AS total_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_date >= NOW() - INTERVAL '1 year'
GROUP BY 1, 2
ORDER BY 1, 2;