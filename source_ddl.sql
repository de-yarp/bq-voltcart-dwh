CREATE TABLE customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email         TEXT NOT NULL UNIQUE,
    first_name    TEXT,
    last_name     TEXT,
    country       TEXT NOT NULL,
    registered_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE categories (
    category_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id  BIGINT,
    unit_price   NUMERIC(8, 2) NOT NULL,
    is_active    BOOL DEFAULT TRUE,
    CONSTRAINT fk_products_category_id FOREIGN KEY (category_id) REFERENCES categories (category_id)
     ON DELETE SET NULL
     ON UPDATE CASCADE,
    CONSTRAINT chk_products_unit_price_positive CHECK (unit_price > 0)
);

CREATE TABLE orders (
    order_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    ordered_at  TIMESTAMPTZ NOT NULL,
    status      TEXT NOT NULL,
    CONSTRAINT fk_orders_customer_id FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
     ON UPDATE CASCADE,
    CONSTRAINT chk_orders_status CHECK (status IN ('pending', 'completed', 'cancelled', 'refunded'))
);

CREATE TABLE order_items (
    order_id      BIGINT NOT NULL,
    product_id    BIGINT NOT NULL,
    quantity      INTEGER NOT NULL,
    unit_price    NUMERIC(8, 2) NOT NULL,
    CONSTRAINT fk_order_items_order_id FOREIGN KEY (order_id) REFERENCES orders (order_id)
     ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product_id FOREIGN KEY (product_id) REFERENCES products (product_id)
     ON UPDATE CASCADE,
    CONSTRAINT pk_order_items_order_product PRIMARY KEY (order_id, product_id),
    CONSTRAINT chk_order_items_quantity_positive CHECK (quantity > 0),
    CONSTRAINT chk_order_items_unit_price_positive CHECK (unit_price > 0)
);

CREATE TABLE payments (
    payment_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id       BIGINT NOT NULL,
    payment_method TEXT NOT NULL,
    amount         NUMERIC(9, 2) NOT NULL,
    payment_status TEXT NOT NULL,
    paid_at        TIMESTAMPTZ,
    CONSTRAINT fk_payments_order_id FOREIGN KEY (order_id) REFERENCES orders (order_id)
     ON UPDATE CASCADE,
    CONSTRAINT chk_payments_amount_positive CHECK (amount > 0),
    CONSTRAINT chk_payments_payment_method CHECK (payment_method IN ('credit_card', 'debit_card', 'paypal', 'bank_transfer')),
    CONSTRAINT chk_payments_payment_status CHECK (payment_status IN ('success', 'failed', 'pending'))
);
