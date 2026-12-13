{{config(materialized='ephemeral')}}

-- Prepares fuel purchase measures and adds a YYYYMMDD key for the purchase date.
SELECT distinct 
       fp.fuel_purchase_id,
       fp.trip_id,
       fp.truck_id,
       fp.driver_id,
       fp.purchase_date,
       TO_CHAR(fp.purchase_date,'YYYYMMDD') :: INT AS purchase_date_id,
       fp.location_city,
       fp.location_state,
       fp.gallons,
       fp.price_per_gallon,
       fp.total_cost,
       fp.fuel_card_number
FROM {{ref('stg_fuel_purchases')}} AS fp