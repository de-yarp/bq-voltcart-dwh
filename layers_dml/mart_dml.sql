-- dim_category
MERGE mart.dim_category AS T
USING (SELECT category_id, category_name FROM clean.categories) AS S
ON T.category_id = S.category_id
WHEN MATCHED AND T.category_name <> S.category_name THEN
  UPDATE SET T.category_name = S.category_name,
             T.updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
  INSERT (category_id, category_name, updated_at)
  VALUES (S.category_id, S.category_name, CURRENT_TIMESTAMP());

-- dim_customer
MERGE mart.dim_customer AS T
USING (
  SELECT c.customer_id, email, first_name, last_name, country,
        DATE(registered_at) AS registered_at,
        DATE_TRUNC(o.first_order_date, MONTH) AS cohort_month
  FROM clean.customers c
  JOIN (
    SELECT customer_id, MIN(DATE(ordered_at)) AS first_order_date
    FROM clean.orders
    GROUP BY customer_id
  ) o
  ON c.customer_id = o.customer_id
) AS S
ON T.customer_id = S.customer_id
WHEN MATCHED AND (
  T.email <> S.email OR
  T.first_name <> S.first_name OR
  T.last_name <> S.last_name OR
  T.country <> S.country
) THEN
  UPDATE SET T.email = S.email,
             T.country = S.country,
             T.first_name = S.first_name,
             T.last_name = S.last_name,
             T.updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
  INSERT (customer_id, email, first_name, last_name, country, registered_at, cohort_month, updated_at)
  VALUES (S.customer_id, S.email, S.first_name, S.last_name, S.country, S.registered_at, S.cohort_month, CURRENT_TIMESTAMP());

-- dim_date
INSERT INTO mart.dim_date (date_id, action_date, action_day, action_month, action_year, action_week, action_weekday_num, action_weekday_name, action_quarter)

WITH order_dates_cast AS (
  SELECT DISTINCT DATE(ordered_at) AS ordered_date
  FROM clean.orders
)

SELECT
  CAST(FORMAT_DATE('%Y%m%d', DATE(ordered_date)) AS INT64) AS date_id,
  ordered_date AS action_date,
  EXTRACT(DAY FROM ordered_date) AS action_day,
  EXTRACT(MONTH FROM ordered_date) AS action_month,
  EXTRACT(YEAR FROM ordered_date) AS action_year,
  EXTRACT(ISOWEEK FROM ordered_date) AS action_week,
  (MOD(EXTRACT(DAYOFWEEK FROM ordered_date) + 5, 7) + 1) AS action_weekday_num,
  FORMAT_DATE('%a', ordered_date) AS action_weekday_name,
  EXTRACT(QUARTER FROM ordered_date) AS action_quarter
FROM order_dates_cast;

-- fact_order_line
INSERT INTO mart.fact_order_line (order_id, product_id, category_id, customer_id, date_id, quantity, unit_price, revenue, ordered_at)
WITH order_items_with_ts AS (
  SELECT o.order_id, oi.product_id, o.customer_id, oi.quantity, oi.unit_price, o.ordered_at,
         CAST(FORMAT_DATE('%Y%m%d', DATE(o.ordered_at)) AS INT64) AS date_id
  FROM clean.orders o
  JOIN clean.order_items oi
  ON o.order_id = oi.order_id
),

order_items_with_ts_and_category AS (
  SELECT oitw.*, p.category_id
  FROM order_items_with_ts oitw
  JOIN clean.products p
  ON oitw.product_id = p.product_id
)

SELECT order_id, product_id, category_id, customer_id, date_id, quantity, unit_price,
       (unit_price * quantity) AS revenue,
       ordered_at
FROM order_items_with_ts_and_category;
