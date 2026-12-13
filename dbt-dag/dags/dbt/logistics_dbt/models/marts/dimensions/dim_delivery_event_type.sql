{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='delivery_event_key',
         on_schema_change='append_new_columns')}}


WITH src as (
SELECT DISTINCT 
      event_type
FROM {{ref('stg_delivery_events')}}
where event_type is not null
union all 
SELECT 
      'unknown'
)


SELECT {{dbt_utils.generate_surrogate_key(['event_type'])}} AS delivery_event_key,
       *
FROM src