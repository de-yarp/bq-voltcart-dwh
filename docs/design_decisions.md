# Design Decisions

## 1. Fact Table Grain — Order-Line
The fact table is at order-line grain (one row per ordered product per order) rather than order grain. An order-grain fact table would make it impossible to track which products and categories contributed to each order without introducing a product dimension that would serve no other analytical purpose. Order-line grain enables revenue and volume analysis by category directly from the fact table, which is the analytics team's primary query pattern.

## 2. Layer Architecture — Three Layers
The three-layer architecture (raw → clean → mart) maps to the industry-standard bronze-silver-gold pattern. Raw is the source landing zone — data is loaded as-is with no transformations, preserving the original state. Clean enforces a tight schema, making data ready for transformation. Mart is the query-optimized layer for the analytics team. Fewer layers would collapse transformation concerns into one step, making the pipeline harder to debug and audit. More layers would add complexity with no analytical benefit for this use case.

## 3. Transformation Contracts
**Raw → Clean:** Primary contract is NULL enforcement — records that violate NOT NULL constraints are filtered out. Data types are tightened. No business logic is applied.

**Clean → Mart:** Data is restructured for analytical consumption. `clean.order_items` is expanded and joined to `clean.orders` and `clean.products` to produce a fully denormalized fact row with all foreign keys and pre-computed revenue. Dimension tables are derived from clean entities with additional attributes (cohort month, calendar breakdowns) that the source system does not track.

## 4. MERGE vs INSERT
Dimensions (`dim_category`, `dim_customer`) use MERGE-based incremental loading because dimension attributes can change without the entity's identity changing — a customer can update their email or relocate to a different country. MERGE handles both new records and attribute updates in a single idempotent script.

`dim_date` uses INSERT because calendar date attributes are immutable — a date's week number or quarter never changes after the fact.

`fact_order_line` uses INSERT because facts represent historical events. A placed order line is a record of something that happened — it is not updated, only appended.

## 5. Partitioning and Clustering
`fact_order_line` is partitioned by `DATE(ordered_at)` and clustered by `category_id` because these are the analytics team's primary filtering and grouping keys. Date-range filtering is present in every reported query pattern. Category is the primary grouping dimension for revenue reporting. These choices were validated by query execution stats — filtering on `ordered_at` reduced bytes scanned from 74.63 MB to 6.57 MB on a representative query.

## 6. Denormalization — No Product Dimension
`category_id` is stored directly on `fact_order_line` rather than being resolved through a product dimension at query time. A product dimension would add a join on every analytical query without providing attributes that the analytics team queries by. This is a deliberate denormalization that reduces query complexity and join cost for the known query patterns.

## 7. No Payment Dimension
Payment data is excluded from the mart layer. The analytics team's stated query patterns — revenue by category, order volume over time, average order value by cohort — do not require payment method, payment status, or payment timing. Including a payment dimension would add a table that no current query uses. It can be added when a concrete analytical need arises.

## 8. Cohort Derivation
Customer cohort is derived from the date of the customer's first order, not from `registered_at`. This is per the project brief definition of cohort. `registered_at` reflects account creation, which may precede any purchasing activity by an arbitrary amount of time and is therefore not a meaningful business segmentation for revenue analysis.

## 9. Cost Analysis

BigQuery charges for queries based on bytes processed and for storage based on logical bytes stored. The primary cost lever for queries is partition pruning — filtering on the partition key eliminates entire partitions from the scan before execution. Storage costs are minimal at this scale but compressed physical storage (14.39 MB vs 74.63 MB logical on `fact_order_line`) reflects BigQuery's automatic compression.

**Concrete example:** Filtering `fact_order_line` via `dim_date` attributes (e.g. `action_week`) rather than directly on `ordered_at` prevents BigQuery from pruning partitions at parse time, resulting in 27.15 MB scanned vs 6.57 MB when the equivalent date range is applied directly to the partition key. All analytical queries in this project filter on `DATE(f.ordered_at)` directly for this reason.
