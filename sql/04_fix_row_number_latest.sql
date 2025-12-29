-- 04_fix_row_number_latest.sql (preferred: pick latest customer record with ROW_NUMBER)
.headers on
.mode column

WITH customers_latest AS (
  SELECT customer_id, customer_name, updated_at
  FROM (
    SELECT
      customer_id,
      customer_name,
      updated_at,
      ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY updated_at DESC
      ) AS rn
    FROM customers
  )
  WHERE rn = 1
)
SELECT
  c.customer_id,
  c.customer_name,
  c.updated_at
FROM customers_latest c
ORDER BY c.customer_id;

-- Use the latest customers to get correct daily revenue
WITH customers_latest AS (
  SELECT customer_id, customer_name
  FROM (
    SELECT
      customer_id,
      customer_name,
      updated_at,
      ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY updated_at DESC
      ) AS rn
    FROM customers
  )
  WHERE rn = 1
)
SELECT
  date(o.order_ts) AS order_date,
  SUM(COALESCE(o.amount, 0)) AS daily_revenue
FROM orders o
JOIN customers_latest c
  ON o.customer_id = c.customer_id
WHERE o.status = 'PAID'
GROUP BY date(o.order_ts)
ORDER BY order_date;
