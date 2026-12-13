{{config(materialized='table')}}

select fp.fuel_purchase_id,
       dt.trips_key,
       dtr.truck_key,
       dd.driver_key,
       dde.Id as IdDate,
       dc.city_key,
       ds.state_key,
       fp.purchase_date,
       fp.gallons,
       fp.price_per_gallon,
       fp.total_cost,
       fp.fuel_card_number
from {{ref('fuel_purchases')}} as fp 
left join {{ref('dim_trips')}} as dt
on fp.trip_id = dt.trip_id
left join {{ref('dim_trucks')}} as dtr
on fp.truck_id = dtr.truck_id
left join {{ref('dim_drivers')}} as dd
on fp.driver_id = dd.driver_id
left join {{ref('dim_date')}} as dde
on fp.purchase_date_id= dde.id
left join {{ref('dim_city')}} as dc
on fp.location_city = dc.city_name
left join {{ref('dim_state')}} as ds
on fp.location_state = ds.state_name