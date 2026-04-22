# VoltCart Data Warehouse — BigQuery

A three-layer data warehouse built on Google BigQuery for VoltCart, a mid-size online electronics retailer. Takes transactional PostgreSQL source data through raw → clean → mart layers and delivers a star schema optimized for revenue and order reporting.

## Project Structure

```
├── analytical_queries/
│   ├── query_1.sql         # Weekly revenue by product category
│   ├── query_2.sql         # Average order value by customer cohort
│   └── query_3.sql         # Order volume YoY comparison
├── data/                   # Generated CSV files (not committed to repo)
│   ├── customers.csv
│   ├── orders.csv
│   ├── order_items.csv
│   ├── products.csv
│   ├── categories.csv
│   └── payments.csv
├── docs/
│   ├── schema_doc.md       # Per-layer, per-table documentation
│   ├── design_decisions.md # Design decisions and trade-offs
│   └── ai_log.md           # AI interaction log
├── layers_ddl/
│   ├── raw_ddl.sql         # Raw layer table definitions
│   ├── clean_ddl.sql       # Clean layer table definitions
│   └── mart_ddl.sql        # Mart layer table definitions (star schema)
├── layers_dml/
│   ├── clean_dml.sql       # Raw → Clean transformation
│   └── mart_dml.sql        # Clean → Mart transformation (MERGE + INSERT)
├── generate_data.py        # Seed data generation script
└── source_ddl.sql          # VoltCart transactional schema (PostgreSQL reference)
```

## Architecture

**Raw** — source data landed as-is from CSV files, no transformations applied.

**Clean** — NULL-filtered, type-enforced records ready for transformation.

**Mart** — star schema with one fact table and three dimensions:
- `fact_order_line` — order-line grain, partitioned by order date, clustered by category
- `dim_customer` — one row per customer with cohort derived from first order date
- `dim_category` — product categories
- `dim_date` — calendar attributes for time-based grouping and filtering

## Prerequisites

- Google Cloud project with BigQuery enabled
- Three BigQuery datasets created: `raw`, `clean`, `mart`
- `bq` CLI installed and authenticated, or access to BigQuery Console
- Python 3 installed (for seed data generation)

## Setup Instructions

### 1. Generate source CSV files

Run the seed data generation script from the project root:

```bash
python generate_data.py
```

This generates all six source CSV files into the `data/` folder. Do not use `uv` to run this script.

### 2. Create datasets

In BigQuery Console or via `bq` CLI:

```bash
bq mk --dataset your-project:raw
bq mk --dataset your-project:clean
bq mk --dataset your-project:mart
```

### 3. Create tables

Run DDL scripts in this order:

```bash
bq query --use_legacy_sql=false < layers_ddl/raw_ddl.sql
bq query --use_legacy_sql=false < layers_ddl/clean_ddl.sql
bq query --use_legacy_sql=false < layers_ddl/mart_ddl.sql
```

### 4. Load CSVs into raw layer

```bash
bq load --source_format=CSV --skip_leading_rows=1 raw.customers data/customers.csv
bq load --source_format=CSV --skip_leading_rows=1 raw.orders data/orders.csv
bq load --source_format=CSV --skip_leading_rows=1 raw.order_items data/order_items.csv
bq load --source_format=CSV --skip_leading_rows=1 raw.products data/products.csv
bq load --source_format=CSV --skip_leading_rows=1 raw.categories data/categories.csv
bq load --source_format=CSV --skip_leading_rows=1 raw.payments data/payments.csv
```

### 5. Run transformations

```bash
bq query --use_legacy_sql=false < layers_dml/clean_dml.sql
bq query --use_legacy_sql=false < layers_dml/mart_dml.sql
```

### 6. Verify row counts

```sql
SELECT 'fact_order_line' AS table_name, COUNT(*) AS rows FROM mart.fact_order_line
UNION ALL
SELECT 'dim_customer', COUNT(*) FROM mart.dim_customer
UNION ALL
SELECT 'dim_category', COUNT(*) FROM mart.dim_category
UNION ALL
SELECT 'dim_date', COUNT(*) FROM mart.dim_date;
```

Expected: ~889k fact rows, ~27k customers, 17 categories, 848 dates.

## Notes

- Mart dimensions use MERGE-based incremental loading — scripts are safe to re-run
- Fact table uses INSERT — re-running will produce duplicates, truncate first if needed
- `source_ddl.sql` is a reference document for the PostgreSQL transactional schema — it is not executed as part of this pipeline
- `generate_data.py` generates all six source CSVs into the `data/` folder — run with `python generate_data.py`, not `uv`
