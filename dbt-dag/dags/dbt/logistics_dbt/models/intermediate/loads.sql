{{config(materialized='ephemeral')}}

-- Prepares load measures and adds a YYYYMMDD key for the load date.
SELECT distinct 
        lds.load_id,
        lds.customer_id,
        lds.route_id,
        lds.weight_lbs,
        lds.pieces,
        lds.revenue,
        lds.fuel_surcharge,
        lds.accessorial_charges,
        lds.load_date,
        TO_CHAR(lds.load_date,'YYYYMMDD') :: INT AS load_date_id
FROM {{ref('stg_loads')}} lds