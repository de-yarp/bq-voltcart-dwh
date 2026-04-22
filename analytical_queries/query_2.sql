-- Average order value by customer cohort and country (cohort: March 2025, country: Austria) — aggregates fact to order grain via CTE before averaging. No date filter applied, full fact table scanned (27.65 MB). Partition pruning not applicable for cohort-based filtering — expected behavior given partition key is ordered_at, not cohort.

WITH customers_cohort_march_2025_at AS (
  SELECT customer_id, cohort_month, country
  FROM mart.dim_customer
  WHERE cohort_month = '2025-03-01'
    AND country = 'AT'
),
cohort_orders AS (
  SELECT f.order_id, ccm.cohort_month, ccm.country,
         SUM(revenue) AS order_value
  FROM mart.fact_order_line f
  JOIN customers_cohort_march_2025_at ccm
  ON f.customer_id = ccm.customer_id
  GROUP BY f.order_id, ccm.cohort_month, ccm.country
)

SELECT cohort_month, country,
       AVG(order_value)
FROM cohort_orders
GROUP BY cohort_month, country
