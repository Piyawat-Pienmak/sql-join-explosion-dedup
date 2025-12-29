-- 03_fix_dedup_groupby.sql (fix by deduplicating customers first using GROUP BY)
.headers on
.mode column

WITH customers_dedup AS (
  SELECT customer_id, MIN(customer_name) AS customer_name
  FROM customers
  GROUP BY customer_id
)
SELECT
  date(o.order_ts) AS order_date,
  SUM(COALESCE(o.amount, 0)) AS daily_revenue
FROM orders o
JOIN customers_dedup c
  ON o.customer_id = c.customer_id
WHERE o.status = 'PAID'
GROUP BY date(o.order_ts)
ORDER BY order_date;
