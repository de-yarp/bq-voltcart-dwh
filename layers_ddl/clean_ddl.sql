CREATE TABLE clean.customers (
    customer_id   INT64 NOT NULL,
    email         STRING NOT NULL,
    first_name    STRING,
    last_name     STRING,
    country       STRING NOT NULL,
    registered_at TIMESTAMP NOT NULL
);

CREATE TABLE clean.categories (
    category_id INT64 NOT NULL,
    category_name STRING NOT NULL
);

CREATE TABLE clean.products (
    product_id   INT64 NOT NULL,
    product_name STRING NOT NULL,
    category_id  INT64 NOT NULL,
    unit_price   NUMERIC NOT NULL,
    is_active    BOOL
);

CREATE TABLE clean.orders (
    order_id    INT64 NOT NULL,
    customer_id INT64 NOT NULL,
    ordered_at  TIMESTAMP NOT NULL,
    status      STRING NOT NULL
);

CREATE TABLE clean.order_items (
    order_id      INT64 NOT NULL,
    product_id    INT64 NOT NULL,
    quantity      INT64 NOT NULL,
    unit_price    NUMERIC NOT NULL
);

CREATE TABLE clean.payments (
    payment_id     INT64 NOT NULL,
    order_id       INT64 NOT NULL,
    payment_method STRING NOT NULL,
    amount         NUMERIC NOT NULL,
    payment_status STRING NOT NULL,
    paid_at        TIMESTAMP
);
