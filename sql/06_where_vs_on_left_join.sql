-- 06_where_vs_on_left_join.sql
-- Demonstrates why filtering on the right table in WHERE can break a LEFT JOIN.
.headers on
.mode column

WITH customers_latest AS (
  SELECT customer_id, customer_name
  FROM (
    SELECT
      customer_id,
      customer_name,
      updated_at,
      ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY updated_at DESC) AS rn
    FROM customers
  )
  WHERE rn = 1
)
-- Correct (filter in ON): keeps customers with no PAID orders (e.g., 'D')
SELECT
  c.customer_id,
  c.customer_name,
  COALESCE(SUM(COALESCE(o.amount, 0)), 0) AS total_paid_revenue
FROM customers_latest c
LEFT JOIN orders o
  ON o.customer_id = c.customer_id
 AND o.status = 'PAID'
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;

-- Wrong (filter in WHERE): turns LEFT JOIN into INNER JOIN for customers with no orders
WITH customers_latest AS (
  SELECT customer_id, customer_name
  FROM (
    SELECT
      customer_id,
      customer_name,
      updated_at,
      ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY updated_at DESC) AS rn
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
WHERE o.status = 'PAID'  -- This removes customers with no matched rows
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;
