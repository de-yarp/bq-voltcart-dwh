CREATE TABLE mart.dim_category (
    category_id   INT64 NOT NULL,
    category_name STRING NOT NULL,
    updated_at    TIMESTAMP NOT NULL
);

CREATE TABLE mart.dim_customer (
    customer_id   INT64 NOT NULL,
    email         STRING NOT NULL,
    country       STRING NOT NULL,
    first_name    STRING,
    last_name     STRING,
    registered_at DATE NOT NULL,
    cohort_month  DATE NOT NULL,
    updated_at    TIMESTAMP NOT NULL
);

CREATE TABLE mart.dim_date (
    date_id        INT64 NOT NULL,
    action_date    DATE NOT NULL,
    action_day     INT64 NOT NULL,
    action_month   INT64 NOT NULL,
    action_year    INT64 NOT NULL,
    action_week    INT64 NOT NULL,
    action_weekday_num INT64 NOT NULL,
    action_weekday_name STRING NOT NULL,
    action_quarter INT64 NOT NULL,
);

CREATE TABLE mart.fact_order_line (
    order_id    INT64 NOT NULL,
    product_id  INT64 NOT NULL,
    category_id INT64 NOT NULL,
    customer_id INT64 NOT NULL,
    date_id     INT64 NOT NULL,
    quantity    INT64 NOT NULL,
    unit_price  NUMERIC NOT NULL,
    revenue     NUMERIC NOT NULL,
    ordered_at  TIMESTAMP NOT NULL
)
PARTITION BY DATE(ordered_at)
CLUSTER BY category_id;
