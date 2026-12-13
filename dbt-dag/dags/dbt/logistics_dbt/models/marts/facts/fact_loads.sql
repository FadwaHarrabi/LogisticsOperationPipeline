{{config(materialized='table')}}

select 
     coalesce(dl.load_key, dl_unknown.load_key) as load_key,
     coalesce(dc.customer_key, dc_unknown.customer_key) as customer_key,
     coalesce(dr.routes_key, dr_unknown.routes_key) as routes_key,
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
left join {{ref('dim_loads')}} as dl_unknown
on dl_unknown.load_id = 'unknown'
left join {{ref('dim_customers')}} as dc
on lds.customer_id = dc.customer_id
left join {{ref('dim_customers')}} as dc_unknown
on dc_unknown.customer_id = 'unknown'
left join {{ref('dim_routes')}} as dr
on lds.route_id = dr.route_id
left join {{ref('dim_routes')}} as dr_unknown
on dr_unknown.route_id = 'unknown'
left join {{ref('dim_date')}} as dde
on lds.load_date_id = dde.id