-- Order volume trends YoY — Q1 2025 vs Q1 2026, counting distinct orders per quarter. UNION of two filtered CTEs, each with precise date range on ordered_at for partition pruning per year. 7.17 MB scanned. Q1 2026 lower volume reflects partial quarter coverage in dataset.

WITH order_volume_q1_2025 AS (
  SELECT d.action_year, d.action_quarter,
  COUNT(DISTINCT f.order_id) AS total_orders
  FROM mart.fact_order_line f
  JOIN mart.dim_date d ON f.date_id = d.date_id
  WHERE DATE(f.ordered_at) BETWEEN (
    SELECT MIN(action_date) FROM mart.dim_date WHERE action_year = 2025 AND action_quarter = 1
    ) AND (
      SELECT MAX(action_date) FROM mart.dim_date WHERE action_year = 2025 AND action_quarter = 1
      )
  GROUP BY d.action_year, d.action_quarter
),
order_volume_q1_2026 AS (
  SELECT d.action_year, d.action_quarter,
  COUNT(DISTINCT f.order_id) AS total_orders
  FROM mart.fact_order_line f
  JOIN mart.dim_date d ON f.date_id = d.date_id
  WHERE DATE(f.ordered_at) BETWEEN (
    SELECT MIN(action_date) FROM mart.dim_date WHERE action_year = 2026 AND action_quarter = 1
    ) AND (
      SELECT MAX(action_date) FROM mart.dim_date WHERE action_year = 2026 AND action_quarter = 1
      )
  GROUP BY d.action_year, d.action_quarter
)

SELECT * FROM order_volume_q1_2025
UNION ALL
SELECT * FROM order_volume_q1_2026
ORDER BY action_year, action_quarter;
