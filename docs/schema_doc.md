# Raw Layer

## raw.customers
- **What it is:** Raw customer records as loaded from the source CSV — one record per registered customer containing identity and registration data. No transformations applied.
- **Grain:** One row per customer.
- **Source:** `customers.csv`
- **Consumers:** `clean.customers`

## raw.orders
- **What it is:** Raw order data tied to a customer and its status, landed as-is from the source CSV.
- **Grain:** One row per order.
- **Source:** `orders.csv`
- **Consumers:** `clean.orders`

## raw.order_items
- **What it is:** Raw order line records, each line contains a product from a particular order and its quantity and pricing details, landed as-is from the source CSV.
- **Grain:** One row per order line.
- **Source:** `order_items.csv`
- **Consumers:** `clean.order_items`

## raw.products
- **What it is:** Raw product data containing product name, price, availability, and category it belongs to, landed as-is from the source CSV.
- **Grain:** One row per product.
- **Source:** `products.csv`
- **Consumers:** `clean.products`

## raw.categories
- **What it is:** Product categories with their IDs and names, landed as-is from the source CSV.
- **Grain:** One row per category.
- **Source:** `categories.csv`
- **Consumers:** `clean.categories`

## raw.payments
- **What it is:** Raw payment records linked to orders, capturing payment status and timing, landed as-is from the source CSV.
- **Grain:** One row per payment attempt.
- **Source:** `payments.csv`
- **Consumers:** `clean.payments`

---

# Clean Layer

## clean.customers
- **What it is:** Clean, NULL-filtered customer records — one record per registered customer containing identity and registration data.
- **Grain:** One row per customer.
- **Source:** `raw.customers`
- **Consumers:** `mart.dim_customer`

## clean.orders
- **What it is:** Clean, NULL-filtered order data tied to a customer and its status.
- **Grain:** One row per order.
- **Source:** `raw.orders`
- **Consumers:** `mart.fact_order_line`

## clean.order_items
- **What it is:** Clean, NULL-filtered order line records, each line contains a product from a particular order and its quantity and pricing details.
- **Grain:** One row per order line.
- **Source:** `raw.order_items`
- **Consumers:** `mart.fact_order_line`

## clean.products
- **What it is:** Clean, NULL-filtered product data containing product name, price, availability, and category it belongs to.
- **Grain:** One row per product.
- **Source:** `raw.products`
- **Consumers:** `mart.fact_order_line`

## clean.categories
- **What it is:** Clean, NULL-filtered product categories with their IDs and names.
- **Grain:** One row per category.
- **Source:** `raw.categories`
- **Consumers:** `mart.dim_category`

## clean.payments
- **What it is:** Clean, NULL-filtered payment records linked to orders, capturing payment status and timing. Does not feed into any mart table — payment attributes are not part of the analytics team's current query patterns.
- **Grain:** One row per payment attempt.
- **Source:** `raw.payments`
- **Consumers:** Analytics who require specific information on payments. Doesn't feed into any mart table.

---

# Mart Layer

## mart.dim_category
- **What it is:** Product category dimension containing category IDs and names. Incrementally loaded via MERGE — new categories are inserted, existing ones updated if changed.
- **Grain:** One row per category.
- **Source:** `clean.categories`
- **Consumers:** `mart.fact_order_line` (during transformation), analytics team (at query time)

## mart.dim_customer
- **What it is:** Customer records — one record per registered customer containing identity, registration data and cohort, derived from their first order date.
- **Grain:** One row per customer.
- **Source:** `clean.customers`, `clean.orders`
- **Consumers:** `mart.fact_order_line` (during transformation), analytics team (at query time)

## mart.dim_date
- **What it is:** Original date broken down into calendar attributes for time-based grouping and filtering.
- **Grain:** One row per date.
- **Source:** `clean.orders`
- **Consumers:** `mart.fact_order_line` (during transformation), analytics team (at query time)

## mart.fact_order_line
- **What it is:** Central fact table at order-line grain — one row per ordered product. Contains foreign keys to all three dimensions and pre-computed revenue (unit_price × quantity). Partitioned by order date, clustered by category ID.
- **Grain:** One row per order line.
- **Source:** `clean.orders`, `clean.order_items`, `clean.products`
- **Consumers:** Analytics team.
