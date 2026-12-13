{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='truck_key',
         on_schema_change='append_new_columns')}}

with src AS (
SELECT DISTINCT
    truck_id,
    unit_number,
    make,
    model_year,
    vin,
    acquisition_date,
    acquisition_mileage,
    fuel_type,
    tank_capacity_gallons,
    status,
    home_terminal

FROM {{ref('stg_trucks')}}

UNION ALL
SELECT

  'unknown',
  'Unknown',
  'Unknown',
  NULL,
  'Unknown',
  NULL,
  NULL,
  'Unknown',
  'Unknown',
  'Unknown',
  'Unknown'
)

SELECT 
    {{dbt_utils.generate_surrogate_key(['truck_id'])}} AS truck_key,
    *
FROM src