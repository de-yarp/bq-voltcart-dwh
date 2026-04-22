-- "Weekly revenue by product category (weeks 1–12, 2025) — filters directly on fact partition key and category cluster, joined to dim_date for week labeling. Demonstrates partition pruning: 6.57 MB scanned vs 74.63 MB total table size."

SELECT d.action_week,
       f.category_id,
       SUM(revenue) AS total_revenue
FROM mart.fact_order_line f
JOIN mart.dim_date d
ON f.date_id = d.date_id
WHERE DATE(f.ordered_at) BETWEEN (
  SELECT MIN(action_date) FROM mart.dim_date WHERE action_week = 1 AND action_year = 2025
  ) AND (
    SELECT MAX(action_date) FROM mart.dim_date WHERE action_week = 12 AND action_year = 2025
    )
AND f.category_id IN (1, 2, 3)
GROUP BY d.action_week, f.category_id
ORDER BY action_week ASC, category_id ASC;
