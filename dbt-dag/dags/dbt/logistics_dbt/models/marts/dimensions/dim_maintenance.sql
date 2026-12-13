{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='maintenance_key',
         on_schema_change='append_new_columns')}}


with src as (
select distinct maintenance_id,
       maintenance_date,
       maintenance_type,
       odometer_reading,
       labor_hours,
       labor_cost,
       parts_cost,
       total_cost,
       facility_location,
       downtime_hours,
       service_description
from {{ref('stg_maintenance_records')}}

union all 

select 'Unknown',
       NULL,
       'Unknown',
       NULL,
       NULL,
       NULL,
       NULL,
       NULL,
       'Unknown',
       NULL,
       'Unknown'
)
select 
    {{dbt_utils.generate_surrogate_key(['maintenance_id'])}} as maintenance_key,
    *
from src