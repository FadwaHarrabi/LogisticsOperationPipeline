{{config(materialized='table')}}

select 
     dsi.safety_incident_key,
     dt.truck_key,
     dd.driver_key,
     tr.trips_key,
     dde.id AS IdDate,
     si.incident_date,
     si.at_fault_flag,
     si.injury_flag,
     si.vehicle_damage_cost,
     si.cargo_damage_cost,
     si.claim_amount,
     si.preventable_flag,
     dc.city_key,
     ds.state_key
from {{ref('safety_incidents')}} as si
left join {{ref('dim_safety_incidents')}} as dsi
on si.incident_id = dsi.incident_id
left join {{ref('dim_trucks')}} as dt
on si.truck_id = dt.truck_id
left join {{ref('dim_drivers')}} as dd
on si.driver_id = dd.driver_id
left join {{ref('dim_trips')}} as tr
on si.trip_id=tr.trip_id
left join {{ref('dim_date')}} dde
on si.incident_date_id=dde.id
left join {{ref('dim_city')}} as dc
on si.location_city = dc.city_name
left join {{ref('dim_state')}} as ds
on si.location_state = ds.state_name