{{ config(materialized='ephemeral') }}

-- Prepares one row per delivery event. Events for a load-trip pair have distinct event_id values and share load_id and trip_id.
SELECT distinct 
    de.event_id,
    de.load_id,
    de.trip_id,
    de.facility_id,
    de.event_type,
    de.scheduled_datetime,
    de.actual_datetime,
    TO_CHAR(de.actual_datetime,'YYYYMMDD') :: INT AS actual_datetime_Id,
    de.detention_minutes,
    de.on_time_flag,
    de.location_city,
    de.location_state
FROM {{ ref('stg_delivery_events') }} AS de