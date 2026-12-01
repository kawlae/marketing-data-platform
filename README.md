# Right Place

*Everything in its right place:* an end-to-end marketing data platform that ingests paid media data, models it into a star schema with dbt, validates data quality with automated tests and runs daily on Airflow.

![dbt lineage graph](docs/lineage.png)

## Architecture

```
Airflow (daily) → Python ingestion → PostgreSQL (raw) → dbt staging → dbt marts (star schema) → analysis
```

| Layer | Tool | Status |
|---|---|---|
| Ingestion | Python (pandas, SQLAlchemy) | ✅ |
| Storage | PostgreSQL on Docker | ✅ |
| Transformation | dbt | ✅ |
| Data quality | dbt tests (14) | ✅ |
| Orchestration | Apache Airflow | ✅ |
| Infrastructure | Terraform | 🔜 |
| CI/CD | GitHub Actions | 🔜 |
| Visualization | Looker Studio | 🔜 |

### Orchestration

Daily Airflow DAG: `generate_sample_data >> load_to_postgres >> dbt_build`, with retries. The raw load is idempotent (truncate + append), so reruns never duplicate data.

![Airflow DAG](docs/airflow_dag.png)

## Data model

Star schema with **grain: one row per campaign per day**.

- `fct_ads_performance`: impressions, clicks, spend, conversions, revenue
- `dim_date`, `dim_campaign`, `dim_platform`

Full diagram: [docs/architecture.md](docs/architecture.md)

## Data quality

Automated dbt tests on every run:
- `unique` and `not_null` on all primary keys
- `relationships` between the fact and every dimension (no orphan keys)
- custom test enforcing the fact table grain

Deduplication and type casting (float → `NUMERIC(12,2)` for money) happen in the staging layer.

## How to run

```bash
# 1. Start Postgres
docker compose up -d

# 2. Generate and load sample data
pip install -r requirements.txt
python ingestion/generate_sample_data.py
python ingestion/load_to_postgres.py

# 3. Build and test the models (Python 3.12 recommended for dbt)
pip install dbt-postgres
cd dbt
dbt build
```

## Project structure

```
├── ingestion/        # Python scripts: generate and load raw data
├── airflow/dags/     # Airflow DAG (daily pipeline)
├── dbt/
│   ├── models/
│   │   ├── staging/  # cleaning, dedup, type casting
│   │   └── marts/    # star schema (dims + fact)
│   └── tests/        # custom data tests
├── sql/              # SQL analysis exercises
├── docs/             # data model and lineage
└── docker-compose.yml
```

## Roadmap

- [x] Local environment with Docker
- [x] Ingestion scripts + sample data
- [x] Star schema design
- [x] dbt models and tests
- [x] Airflow DAG
- [ ] Terraform + CI/CD
- [ ] Dashboard

## Data

Public and synthetic data only — no client data.
