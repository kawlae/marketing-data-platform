from datetime import datetime, timedelta
from pathlib import Path

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator

# Project root = two levels above this file (airflow/dags/ -> project root),
# so the DAG works no matter where the repository is cloned
PROJECT_DIR = str(Path(__file__).resolve().parents[2])
VENV_BIN = f"{PROJECT_DIR}/.venv/bin"  # pipeline env (pandas, dbt), separate from Airflow

default_args = {
    "owner": "kawlae",
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
}

with DAG(
    dag_id="marketing_pipeline",
    description="Generate ads data, load into Postgres (raw) and run dbt build",
    start_date=datetime(2026, 11, 1),
    schedule="@daily",
    catchup=False,
    default_args=default_args,
    tags=["marketing", "dbt"],
) as dag:

    generate_data = BashOperator(
        task_id="generate_sample_data",
        bash_command=f"cd {PROJECT_DIR} && {VENV_BIN}/python ingestion/generate_sample_data.py",
    )

    load_raw = BashOperator(
        task_id="load_to_postgres",
        bash_command=f"cd {PROJECT_DIR} && {VENV_BIN}/python ingestion/load_to_postgres.py",
    )

    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command=f"cd {PROJECT_DIR}/dbt && {VENV_BIN}/dbt build",
    )

    generate_data >> load_raw >> dbt_build