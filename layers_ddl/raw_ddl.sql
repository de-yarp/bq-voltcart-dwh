CREATE TABLE raw.customers (
    customer_id   INT64,
    email         STRING,
    first_name    STRING,
    last_name     STRING,
    country       STRING,
    registered_at TIMESTAMP
);

CREATE TABLE raw.categories (
    category_id INT64,
    category_name STRING
);

CREATE TABLE raw.products (
    product_id   INT64,
    product_name STRING,
    category_id  INT64,
    unit_price   NUMERIC,
    is_active    BOOL
);

CREATE TABLE raw.orders (
    order_id    INT64,
    customer_id INT64,
    ordered_at  TIMESTAMP,
    status      STRING
);

CREATE TABLE raw.order_items (
    order_id      INT64,
    product_id    INT64,
    quantity      INT64,
    unit_price    NUMERIC
);

CREATE TABLE raw.payments (
    payment_id     INT64,
    order_id       INT64,
    payment_method STRING,
    amount         NUMERIC,
    payment_status STRING,
    paid_at        TIMESTAMP
);
