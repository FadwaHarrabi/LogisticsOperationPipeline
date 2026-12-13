{{config(materialized='ephemeral')}}

-- Prepares incident details and costs and adds a YYYYMMDD key for the incident date.
SELECT distinct
     fi.incident_id,
     fi.truck_id,
     fi.trip_id,
     fi.driver_id,
     fi.incident_date,
     TO_CHAR(fi.incident_date,'YYYYMMDD') ::INT AS incident_date_id,
     fi.location_city,
     fi.location_state,
     fi.at_fault_flag,
     fi.injury_flag,
     fi.vehicle_damage_cost,
     fi.cargo_damage_cost,
     fi.claim_amount,
     fi.preventable_flag,

FROM {{ref('stg_safety_incidents')}} fi