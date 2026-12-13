{{config(materialized='ephemeral')}}

-- Prepares trip performance data and adds a YYYYMMDD key for the dispatch date.
SELECT distinct 
    tr.trip_id,
    tr.load_id,
    tr.driver_id,
    tr.truck_id,
    tr.trailer_id,
    tr.dispatch_date,
    tr.actual_distance_miles,
    tr.actual_duration_hours,
    tr.fuel_gallons_used,
    tr.average_mpg,
    tr.idle_time_hours,
    TO_CHAR(tr.dispatch_date,'YYYYMMDD') ::INT AS dispatch_date_id
   


FROM {{ref('stg_trips')}} AS tr