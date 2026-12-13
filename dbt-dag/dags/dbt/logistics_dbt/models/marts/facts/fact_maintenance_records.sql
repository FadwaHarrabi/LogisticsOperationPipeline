{{config(materialized='table')}}

select 
    
    coalesce(m.maintenance_key, m_unknown.maintenance_key) as maintenance_key,
    coalesce(tr.truck_key, tr_unknown.truck_key) as truck_key,
    mr.maintenance_date,
    mr.labor_cost,
    mr.parts_cost,
    mr.total_cost,
    dd.id as IdDate
from {{ref('maintenance_records')}} as mr 
left join {{ref('dim_maintenance')}} as m
on mr.maintenance_id=m.maintenance_id
left join {{ref('dim_maintenance')}} as m_unknown
on m_unknown.maintenance_id = 'Unknown'
left join {{ref('dim_trucks')}} as tr
on mr.truck_id=tr.truck_id
left join {{ref('dim_trucks')}} as tr_unknown
on tr_unknown.truck_id = 'unknown'
left join {{ref('dim_date')}} as dd
on mr.maintenance_date_id=dd.id
