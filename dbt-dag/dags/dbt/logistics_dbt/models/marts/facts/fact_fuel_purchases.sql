{{config(materialized='table')}}

select fp.fuel_purchase_id,
       coalesce(dt.trips_key, dt_unknown.trips_key) as trips_key,
       coalesce(dtr.truck_key, dtr_unknown.truck_key) as truck_key,
       coalesce(dd.driver_key, dd_unknown.driver_key) as driver_key,
       dde.Id as IdDate,
       coalesce(dc.city_key, dc_unknown.city_key) as city_key,
       coalesce(ds.state_key, ds_unknown.state_key) as state_key,
       fp.purchase_date,
       fp.gallons,
       fp.price_per_gallon,
       fp.total_cost
from {{ref('fuel_purchases')}} as fp 
left join {{ref('dim_trips')}} as dt
on fp.trip_id = dt.trip_id
left join {{ref('dim_trips')}} as dt_unknown
on dt_unknown.trip_id = 'unknown'
left join {{ref('dim_trucks')}} as dtr
on fp.truck_id = dtr.truck_id
left join {{ref('dim_trucks')}} as dtr_unknown
on dtr_unknown.truck_id = 'unknown'
left join {{ref('dim_drivers')}} as dd
on fp.driver_id = dd.driver_id
left join {{ref('dim_drivers')}} as dd_unknown
on dd_unknown.driver_id = 'unknown'
left join {{ref('dim_date')}} as dde
on fp.purchase_date_id= dde.id
left join {{ref('dim_city')}} as dc
on fp.location_city = dc.city_name
left join {{ref('dim_city')}} as dc_unknown
on dc_unknown.city_name = 'unknown'
left join {{ref('dim_state')}} as ds
on fp.location_state = ds.state_name
left join {{ref('dim_state')}} as ds_unknown
on ds_unknown.state_name = 'unknown'