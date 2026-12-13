{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='driver_key',
         on_schema_change='append_new_columns')}}

with src AS (

SELECT DISTINCT
     driver_id,
     first_name,
     last_name,
     full_name,
     hire_date,
     termination_date,
     license_number,
     license_state,
     date_of_birth,
     home_terminal,
     employment_status,
     cdl_class,
     years_experience,
     age
FROM {{ref('stg_drivers')}}

UNION ALL
SELECT 
  'unknown',
  'Unknown',
  'Unknown',
  'Unknown',
    NULL,
    NULL,
    'Unknown',
    'Unknown',
    NULL,
    'Unknown',
    'Unknown',
    'Unknown',
    NULL,
    NULL
)


SELECT 
   {{dbt_utils.generate_surrogate_key(['driver_id'])}} AS driver_key,
   *
FROM src