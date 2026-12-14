-- Q1. Cohort size: customers whose first order was in each month
SELECT substr(first_date, 1, 7) AS cohort, COUNT(*) AS customers
FROM (SELECT customer_id, MIN(order_date) AS first_date FROM orders GROUP BY customer_id)
GROUP BY cohort
ORDER BY cohort;

-- Q2. Retention in long format: how many customers of each cohort were active N months later
WITH first_order AS (
  SELECT customer_id, substr(MIN(order_date), 1, 7) AS cohort
  FROM orders
  GROUP BY customer_id
),
activity AS (
  SELECT DISTINCT o.customer_id, f.cohort,
         (CAST(substr(o.order_date,1,4) AS INTEGER) * 12 + CAST(substr(o.order_date,6,2) AS INTEGER))
       - (CAST(substr(f.cohort,1,4) AS INTEGER) * 12 + CAST(substr(f.cohort,6,2) AS INTEGER)) AS month_number
  FROM orders o
  JOIN first_order f ON f.customer_id = o.customer_id
),
cohort_size AS (
  SELECT cohort, COUNT(*) AS size FROM first_order GROUP BY cohort
)
SELECT a.cohort, s.size AS cohort_size, a.month_number,
       COUNT(*) AS active_customers,
       ROUND(100.0 * COUNT(*) / s.size, 1) AS retention_pct
FROM activity a
JOIN cohort_size s ON s.cohort = a.cohort
GROUP BY a.cohort, a.month_number
ORDER BY a.cohort, a.month_number;

-- Q3. Retention grid (one row per cohort, one column per month number)
-- Note: 0.0 in the lower right means that month has not happened yet in the data (data ends in June 2026)
WITH first_order AS (
  SELECT customer_id, substr(MIN(order_date), 1, 7) AS cohort
  FROM orders
  GROUP BY customer_id
),
activity AS (
  SELECT DISTINCT o.customer_id, f.cohort,
         (CAST(substr(o.order_date,1,4) AS INTEGER) * 12 + CAST(substr(o.order_date,6,2) AS INTEGER))
       - (CAST(substr(f.cohort,1,4) AS INTEGER) * 12 + CAST(substr(f.cohort,6,2) AS INTEGER)) AS month_number
  FROM orders o
  JOIN first_order f ON f.customer_id = o.customer_id
)
SELECT cohort,
       COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_id END) AS m0,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_number = 1 THEN customer_id END) / COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_id END), 1) AS m1_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_number = 2 THEN customer_id END) / COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_id END), 1) AS m2_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_number = 3 THEN customer_id END) / COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_id END), 1) AS m3_pct
FROM activity
GROUP BY cohort
ORDER BY cohort;

-- Q4. Average month-1 retention across cohorts that have a month 1
WITH first_order AS (
  SELECT customer_id, substr(MIN(order_date), 1, 7) AS cohort FROM orders GROUP BY customer_id
),
m1 AS (
  SELECT f.cohort, COUNT(DISTINCT f.customer_id) AS size,
         COUNT(DISTINCT CASE WHEN substr(o.order_date,1,7) = strftime('%Y-%m', date(f.cohort || '-01', '+1 month')) THEN o.customer_id END) AS back
  FROM first_order f
  JOIN orders o ON o.customer_id = f.customer_id
  WHERE f.cohort < '2026-06'
  GROUP BY f.cohort
)
SELECT SUM(size) AS customers, SUM(back) AS returned_in_month_1,
       ROUND(100.0 * SUM(back) / SUM(size), 1) AS month_1_retention_pct
FROM m1;
