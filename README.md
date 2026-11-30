# Olist Analytics Engineering (dbt + DuckDB)

An analytics engineering project that models the order lifecycle of
[Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), a Brazilian
e-commerce marketplace, to track operational KPIs such as on-time delivery and lead time.

## Stack

- dbt-core 1.12 with the dbt-duckdb adapter
- DuckDB (local, file-based warehouse)
- Data: Brazilian E-Commerce Public Dataset by Olist (Kaggle, CC BY-NC-SA 4.0)

## Project structure

- **Sources**: raw CSV files read directly by DuckDB (no loading step)
- **Staging**: 8 models, one per source table (renaming, type casting)
- **Seeds**: `order_status_mapping` groups 8 order statuses into 4 lifecycle groups
- **Tests**: 39 data tests (primary keys, foreign keys, accepted values)
- **Marts**: coming in Week 2 (`fct_order_lifecycle`, dimensions)

## How to run

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# download the dataset from Kaggle and unzip the CSV files into data/
dbt build
```

## Status

- [x] Week 1: sources, staging models, tests, seed
- [ ] Week 2: marts (`fct_order_lifecycle`, dimensions)