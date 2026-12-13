{{config(materialized='incremental', 
         incremental_strategy='merge', 
         unique_key='facility_key',
         on_schema_change='append_new_columns')}}

WITH src as(
SELECT DISTINCT
        facility_id,
        facility_name,
        facility_type,
        city,
        state,
        latitude,
        longitude,
        dock_doors,
        capacity,
FROM {{ref('stg_facilities')}}

UNION ALL 

SELECT 
       'unknown',
         'Unknown',
          'Unknown',
          'Unknown',
          'Unknown',
          null::number(18,2),
          null::number(18,2),
          null::integer,
            'Unknown'
)
SELECT {{dbt_utils.generate_surrogate_key(['facility_id'])}} AS facility_key,
*   
FROM SRC