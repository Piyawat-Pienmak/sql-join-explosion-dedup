-- 02_bad_join.sql (join explosion: inflated revenue because customers has duplicate keys)
.headers on
.mode column

SELECT
  date(o.order_ts) AS order_date,
  SUM(COALESCE(o.amount, 0)) AS daily_revenue
FROM orders o
JOIN customers c
  ON o.customer_id = c.customer_id
WHERE o.status = 'PAID'
GROUP BY date(o.order_ts)
ORDER BY order_date;

-- Expected: revenue is inflated for dates that include customer_id 'A'
