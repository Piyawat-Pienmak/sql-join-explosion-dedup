# SQL Join Explosion + Dedup (SQLite)

A mini SQL portfolio project showing a very common real-world bug: **metrics become inflated due to duplicate joins** (“join explosion”), and how to fix it with proper **dedup** patterns.

## Concepts covered
- Detecting **join explosion** (duplicated dimension keys inflate totals)
- Fixing with:
  - `GROUP BY`/`MIN()` dedup (simple)
  - `ROW_NUMBER() OVER (...)` to pick the **latest** record per key (preferred)
- `LEFT JOIN` + filtering in `ON` vs `WHERE` (keep 0-order customers)
- NULL-safe metrics with `COALESCE`

## Quick demo

**First-time setup (required once):**
```bash
sqlite3 practice.db < sql/01_data.sql
```

### Demo 1 — The bug: join explosion inflates revenue
```bash
sqlite3 practice.db < sql/02_bad_join.sql
```

Expected output (inflated because customer `A` is duplicated in `customers`):
```
order_date   daily_revenue
2025-12-25   400.0
2025-12-26   300.0
```

### Demo 2 — Fix: deduplicate customers before joining (preferred: latest wins)
```bash
sqlite3 practice.db < sql/04_fix_row_number_latest.sql
```

Expected output (correct):
```
order_date   daily_revenue
2025-12-25   300.0
2025-12-26   150.0
```

### Demo 3 — Keep 0-order customers: LEFT JOIN filter in ON
```bash
sqlite3 practice.db < sql/05_all_customers_revenue_left_join.sql
```

Expected output (includes `D` with 0 revenue):
```
customer_id  customer_name  total_paid_revenue
A            Alice_v2        250.0
B            Bob             200.0
C            Charlie         0
D            Diana           0
```

### Demo 4 — Pitfall: WHERE filter breaks LEFT JOIN
```bash
sqlite3 practice.db < sql/06_where_vs_on_left_join.sql
```

Expected behavior:
- **Correct query** includes `D`
- **Wrong query** (filter in `WHERE`) removes `D` completely

> Tip: Add screenshots (optional) under each demo using `assets/*.png` like you did in repo1.

## Requirements
- macOS Terminal
- SQLite CLI (bundled with macOS)

## How to run

### 1) Create data (required once)
```bash
sqlite3 practice.db < sql/01_data.sql
```

### 2) Show the bug: inflated daily revenue (bad join)
```bash
sqlite3 practice.db < sql/02_bad_join.sql
```

### 3) Fix #1: dedup customers with GROUP BY
```bash
sqlite3 practice.db < sql/03_fix_dedup_groupby.sql
```

### 4) Fix #2: dedup customers with ROW_NUMBER (latest wins)
```bash
sqlite3 practice.db < sql/04_fix_row_number_latest.sql
```

### 5) All customers + total paid revenue (include 0 revenue customers)
```bash
sqlite3 practice.db < sql/05_all_customers_revenue_left_join.sql
```

### 6) LEFT JOIN filter pitfall: WHERE vs ON
```bash
sqlite3 practice.db < sql/06_where_vs_on_left_join.sql
```

## Script map
- `sql/01_data.sql` — Build `customers` + `orders` with intentional duplicates and edge cases
- `sql/02_bad_join.sql` — Demonstrate join explosion (inflated revenue)
- `sql/03_fix_dedup_groupby.sql` — Fix via dedup customers (GROUP BY)
- `sql/04_fix_row_number_latest.sql` — Fix via latest record per key (ROW_NUMBER)
- `sql/05_all_customers_revenue_left_join.sql` — LEFT JOIN + COALESCE to keep 0-order customers
- `sql/06_where_vs_on_left_join.sql` — Shows why filtering in WHERE breaks LEFT JOIN
