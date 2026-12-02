import os
from datetime import datetime
from pathlib import Path

from cosmos import DbtDag,ProjectConfig,ProfileConfig,ExecutionConfig
from cosmos.profiles import SnowflakeUserPasswordProfileMapping


profile_config=ProfileConfig(
      profile_name="logistics_dbt",
      target_name="dev",
      profile_mapping=SnowflakeUserPasswordProfileMapping(
        conn_id="snow_conn",
        profile_args={"database":"logistics","schema":"logistics"}
      )
)


dbt_snowflake_dag=DbtDag(
    dag_id="dbt_dag",
    project_config=ProjectConfig("/usr/local/airflow/dags/dbt/logistics_dbt"),
    profile_config=profile_config,
    execution_config=ExecutionConfig(
        dbt_executable_path=f"{os.environ['AIRFLOW_HOME']}/dbt_venv/bin/dbt"
    ),
    operator_args={"install_deps" :True},
    schedule="@daily",
    start_date=datetime(2026,11,30),
    catchup=False
)