{{config(materialized='view')}}

-- Cleans route endpoints, typical distance, transit time, and rate attributes.
SELECT
   CAST(route_id AS VARCHAR(255)) AS route_id,
   CAST(origin_city AS VARCHAR(255)) AS origin_city,
   CAST(origin_state AS VARCHAR(255)) AS origin_state,
   CAST(destination_city AS VARCHAR(255)) AS destination_city,
   CAST(destination_state AS VARCHAR(255)) AS destination_state,
   typical_distance_miles,
   base_rate_per_mile,
   fuel_surcharge_rate,
   CAST(typical_transit_days AS INTEGER) AS typical_transit_days
   


FROM {{source('logistics','routes')}}