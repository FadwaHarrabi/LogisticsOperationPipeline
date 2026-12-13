{{config(materialized='table')}}

select  coalesce(tr.trips_key, tr_unknown.trips_key) as trips_key,
        trs.dispatch_date,
        trs.actual_distance_miles,
        trs.actual_duration_hours,
        trs.fuel_gallons_used,
        trs.average_mpg,
        trs.idle_time_hours,
        coalesce(lds.load_key, lds_unknown.load_key) as load_key,
        coalesce(dr.driver_key, dr_unknown.driver_key) as driver_key,
        coalesce(trc.truck_key, trc_unknown.truck_key) as truck_key,
        coalesce(tsr.trailer_key, tsr_unknown.trailer_key) as trailer_key,
        dd.id AS IdDate


from {{ref('trips')}} as trs
left join {{ref('dim_trips')}} as tr
on trs.trip_id=tr.trip_id
left join {{ref('dim_trips')}} as tr_unknown
on tr_unknown.trip_id = 'unknown'
left join {{ref('dim_loads')}} as lds
on trs.load_id=lds.load_id
left join {{ref('dim_loads')}} as lds_unknown
on lds_unknown.load_id = 'unknown'
left join {{ref('dim_drivers')}} as dr
on trs.driver_id=dr.driver_id
left join {{ref('dim_drivers')}} as dr_unknown
on dr_unknown.driver_id = 'unknown'
left join {{ref('dim_trucks')}} as trc
on trs.truck_id=trc.truck_id
left join {{ref('dim_trucks')}} as trc_unknown
on trc_unknown.truck_id = 'unknown'
left join {{ref('dim_trailers')}} as tsr
on trs.trailer_id=tsr.trailer_id
left join {{ref('dim_trailers')}} as tsr_unknown
on tsr_unknown.trailer_id = 'unknown'
left join {{ref('dim_date')}} as dd
on trs.dispatch_date_id=dd.id