{{config(materialized='table')}}

select 
    
    m.maintenance_key,
    tr.truck_key,
    mr.maintenance_date,
    mr.labor_cost,
    mr.parts_cost,
    mr.total_cost,
    dd.id as IdDate
from {{ref('maintenance_records')}} as mr 
left join {{ref('dim_maintenance')}} as m
on mr.maintenance_id=m.maintenance_id
left join {{ref('dim_trucks')}} as tr
on mr.truck_id=tr.truck_id
left join {{ref('dim_date')}} as dd
on mr.maintenance_date_id=dd.id
