{{config(materialized='table')}}

select 
     coalesce(dsi.safety_incident_key, dsi_unknown.safety_incident_key) as safety_incident_key,
     coalesce(dt.truck_key, dt_unknown.truck_key) as truck_key,
     coalesce(dd.driver_key, dd_unknown.driver_key) as driver_key,
     coalesce(tr.trips_key, tr_unknown.trips_key) as trips_key,
     dde.id AS IdDate,
     si.incident_date,
     si.at_fault_flag,
     si.injury_flag,
     si.vehicle_damage_cost,
     si.cargo_damage_cost,
     si.claim_amount,
     si.preventable_flag,
     coalesce(dc.city_key, dc_unknown.city_key) as city_key,
     coalesce(ds.state_key, ds_unknown.state_key) as state_key
from {{ref('safety_incidents')}} as si
left join {{ref('dim_safety_incidents')}} as dsi
on si.incident_id = dsi.incident_id
left join {{ref('dim_safety_incidents')}} as dsi_unknown
on dsi_unknown.incident_id = 'unknown'
left join {{ref('dim_trucks')}} as dt
on si.truck_id = dt.truck_id
left join {{ref('dim_trucks')}} as dt_unknown
on dt_unknown.truck_id = 'unknown'
left join {{ref('dim_drivers')}} as dd
on si.driver_id = dd.driver_id
left join {{ref('dim_drivers')}} as dd_unknown
on dd_unknown.driver_id = 'unknown'
left join {{ref('dim_trips')}} as tr
on si.trip_id=tr.trip_id
left join {{ref('dim_trips')}} as tr_unknown
on tr_unknown.trip_id = 'unknown'
left join {{ref('dim_date')}} dde
on si.incident_date_id=dde.id
left join {{ref('dim_city')}} as dc
on si.location_city = dc.city_name
left join {{ref('dim_city')}} as dc_unknown
on dc_unknown.city_name = 'unknown'
left join {{ref('dim_state')}} as ds
on si.location_state = ds.state_name
left join {{ref('dim_state')}} as ds_unknown
on ds_unknown.state_name = 'unknown'