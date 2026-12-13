{{config(materialized='table')}}

select 
     dl.load_key,
     dc.customer_key,
     dr.routes_key,
     lds.weight_lbs,
     lds.pieces,
     lds.revenue,
     lds.fuel_surcharge,
     lds.accessorial_charges,
     lds.load_date,
     dde.Id as IdDate,
from {{ref('loads')}} as lds
left join {{ref('dim_loads')}} as dl
on lds.load_id = dl.load_id
left join {{ref('dim_customers')}} as dc
on lds.customer_id = dc.customer_id
left join {{ref('dim_routes')}} as dr
on lds.route_id = dr.route_id
left join {{ref('dim_date')}} as dde
on lds.load_date_id = dde.id