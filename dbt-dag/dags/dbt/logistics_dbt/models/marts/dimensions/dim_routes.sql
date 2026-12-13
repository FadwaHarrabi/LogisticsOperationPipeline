{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='routes_key',
         on_schema_change='append_new_columns')}}

with src as (select DISTINCT
      route_id,
      origin_city,
      origin_state,
      destination_city,
      destination_state,
      typical_distance_miles,
      base_rate_per_mile,
      fuel_surcharge_rate,
      typical_transit_days
from {{ref('stg_routes')}}

union all
 select 
      'unknown',
      'unknown',
      'unknown',
      'unknown',
      'unknown',
       NULL,
       NULL,
       NULL,
       NULL

)
select 
    {{dbt_utils.generate_surrogate_key(['route_id'])}} AS routes_key,
    *   
from src