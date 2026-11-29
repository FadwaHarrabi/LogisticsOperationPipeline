{{config(materialized='ephemeral')}}

SELECT maintenance_id,
       truck_id,
       maintenance_date,
       TO_CHAR(maintenance_date,'YYYYMMDD') :: INT AS maintenance_date_id,
       odometer_reading,
       labor_hours,
       labor_cost,
       parts_cost,
       total_cost,
       downtime_hours
FROM {{ref('stg_maintenance_records')}}