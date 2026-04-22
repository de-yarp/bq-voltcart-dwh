INSERT INTO clean.categories (category_id, category_name)
SELECT category_id, category_name FROM raw.categories
WHERE category_id IS NOT NULL
  AND category_name IS NOT NULL;

INSERT INTO clean.customers (customer_id, email, first_name, last_name, country, registered_at)
SELECT customer_id, email, first_name, last_name, country, registered_at
FROM raw.customers
WHERE customer_id IS NOT NULL
  AND email IS NOT NULL
  AND country IS NOT NULL
  AND registered_at IS NOT NULL;

INSERT INTO clean.order_items (order_id, product_id, quantity, unit_price)
SELECT order_id, product_id, quantity, unit_price
FROM raw.order_items
WHERE order_id IS NOT NULL
  AND product_id IS NOT NULL
  AND quantity IS NOT NULL
  AND unit_price IS NOT NULL;

INSERT INTO clean.orders (order_id, customer_id, ordered_at, status)
SELECT order_id, customer_id, ordered_at, status
FROM raw.orders
WHERE order_id IS NOT NULL
  AND customer_id IS NOT NULL
  AND ordered_at IS NOT NULL
  AND status IS NOT NULL;

INSERT INTO clean.payments (payment_id, order_id, payment_method, amount, payment_status, paid_at)
SELECT payment_id, order_id, payment_method, amount, payment_status, paid_at
FROM raw.payments
WHERE payment_id IS NOT NULL
  AND order_id IS NOT NULL
  AND payment_method IS NOT NULL
  AND amount IS NOT NULL
  AND payment_status IS NOT NULL;

INSERT INTO clean.products (product_id, product_name, category_id, unit_price, is_active)
SELECT * FROM raw.products
WHERE product_id IS NOT NULL
  AND product_name IS NOT NULL
  AND category_id IS NOT NULL
  AND unit_price IS NOT NULL
