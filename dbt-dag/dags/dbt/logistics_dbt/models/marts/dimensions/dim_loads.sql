{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='load_key',
         on_schema_change='append_new_columns')}}

with src as (select distinct load_id,
       load_date,
       load_type,
       weight_lbs,
       pieces,
       revenue,
       fuel_surcharge,
       accessorial_charges,
       load_status,
       booking_type

from {{ref('stg_loads')}}
union all
select 'unknown',
       NULL,
       'unknown',
       NULL,
       NULL,
       NULL,
       NULL,
       NULL,
       'unknown',
       'unknown'

)
select 
    {{dbt_utils.generate_surrogate_key(['load_id'])}} as load_key,
    *
from src