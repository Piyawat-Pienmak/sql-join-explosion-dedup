-- 01_data.sql (create sample data for join explosion + dedup)
.headers on
.mode column

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id   TEXT,
  customer_name TEXT,
  updated_at    TEXT
);

-- Duplicate customer_id 'A' on purpose (two versions)
INSERT INTO customers VALUES
('A','Alice','2025-12-01'),
('A','Alice_v2','2025-12-20'),
('B','Bob','2025-12-05'),
('C','Charlie','2025-12-10'),
('D','Diana','2025-12-15'); -- will have no orders

CREATE TABLE orders (
  order_id    INTEGER,
  customer_id TEXT,
  order_ts    TEXT,
  amount      REAL,
  status      TEXT
);

-- Includes: canceled order + NULL amount + customer without orders (D)
INSERT INTO orders VALUES
(1,'A','2025-12-25 10:00:00',100,'PAID'),
(2,'B','2025-12-25 11:00:00',200,'PAID'),
(3,'A','2025-12-26 09:00:00',150,'PAID'),
(4,'B','2025-12-26 12:00:00', 50,'CANCELED'),
(5,'C','2025-12-26 15:00:00', NULL,'PAID');

-- Show raw data
SELECT * FROM customers ORDER BY customer_id, updated_at;
SELECT * FROM orders ORDER BY order_ts;
