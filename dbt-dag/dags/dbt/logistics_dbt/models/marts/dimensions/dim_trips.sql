{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='trips_key',
         on_schema_change='append_new_columns')}}

with src AS (
SELECT distinct trip_id,
        dispatch_date,
        actual_distance_miles,
        actual_duration_hours,
        fuel_gallons_used,
        average_mpg,
        idle_time_hours,
        trip_status
FROM {{ref('stg_trips')}}
union all
SELECT 'unknown',
       NULL,
       NULL,
       NULL,
       NULL,
       NULL,
       NULL,
         'unknown'
)
SELECT 
    {{dbt_utils.generate_surrogate_key(['trip_id'])}} AS trips_key,
    *
FROM src