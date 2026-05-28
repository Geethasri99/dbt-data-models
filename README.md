# dbt-data-models

Production-grade dbt project with layered SQL models for a retail analytics use case on Snowflake. Implements the medallion architecture pattern with staging, intermediate, and marts layers, complete with schema tests and documentation.

## Architecture

```
Raw Sources (Snowflake)
       │
       ▼
┌─────────────┐
│   Staging   │  stg_orders.sql — clean, rename, cast raw data
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    Marts    │  fct_customer_revenue.sql — customer metrics & tier
└─────────────┘
```

## Models

### Staging Layer (`models/staging/`)
| Model | Description |
|---|---|
| `stg_orders` | Cleans raw orders: casts types, normalises status/currency/region, filters nulls |

### Marts Layer (`models/marts/`)
| Model | Description |
|---|---|
| `fct_customer_revenue` | Aggregates revenue per customer with tier classification (platinum/gold/silver/bronze) |

## Features

- **Type-safe casting** — dates, timestamps, and decimals explicitly cast at the staging layer
- - **Null filtering** — invalid records removed before any downstream joins
  - - **Customer segmentation** — revenue-based tier logic (platinum ≥ $10k, gold ≥ $5k, silver ≥ $1k)
    - - **Schema tests** — `not_null`, `unique`, and `accepted_values` via `schema.yml`
      - - **Jinja templating** — `{{ source() }}` and `{{ ref() }}` macros for dependency tracking
        - - **Snowflake optimised** — uses `datediff`, `current_timestamp()`, and Snowflake-native SQL
         
          - ## Project Structure
         
          - ```
            dbt-data-models/
            ├── models/
            │   ├── staging/
            │   │   ├── stg_orders.sql
            │   │   └── schema.yml
            │   └── marts/
            │       └── fct_customer_revenue.sql
            ├── dbt_project.yml
            └── README.md
            ```

            ## Quick Start

            ```bash
            # Install dbt with Snowflake adapter
            pip install dbt-snowflake

            # Configure your profile in ~/.dbt/profiles.yml
            # then run:
            dbt deps
            dbt seed
            dbt run
            dbt test
            dbt docs generate && dbt docs serve
            ```

            ## Tech Stack

            - **dbt Core** — SQL transformation framework
            - - **Snowflake** — cloud data warehouse
              - - **Jinja2** — templating for dynamic SQL
                - - **YAML** — schema definitions and tests
