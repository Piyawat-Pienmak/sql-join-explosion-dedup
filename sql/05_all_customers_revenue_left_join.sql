-- 05_all_customers_revenue_left_join.sql
-- Show ALL customers (including those with no PAID orders) with total paid revenue.
.headers on
.mode column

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
  c.customer_id,
  c.customer_name,
  COALESCE(SUM(COALESCE(o.amount, 0)), 0) AS total_paid_revenue
FROM customers_latest c
LEFT JOIN orders o
  ON o.customer_id = c.customer_id
 AND o.status = 'PAID'          -- IMPORTANT: filter in ON keeps customers with no orders
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;
