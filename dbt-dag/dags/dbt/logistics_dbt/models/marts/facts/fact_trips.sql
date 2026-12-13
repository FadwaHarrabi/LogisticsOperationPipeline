{{config(materialized='table')}}

select  tr.trips_key,
        trs.dispatch_date,
        trs.actual_distance_miles,
        trs.actual_duration_hours,
        trs.fuel_gallons_used,
        trs.average_mpg,
        trs.idle_time_hours,
        lds.load_key,
        dr.driver_key,
        trc.truck_key,
        tsr.trailer_key,
        dd.id AS IdDate


from {{ref('trips')}} as trs
left join {{ref('dim_trips')}} as tr
on trs.trip_id=tr.trip_id
left join {{ref('dim_loads')}} as lds
on trs.load_id=lds.load_id
left join {{ref('dim_drivers')}} as dr
on trs.driver_id=dr.driver_id
left join {{ref('dim_trucks')}} as trc
on trs.truck_id=trc.truck_id
left join {{ref('dim_trailers')}} as tsr
on trs.trailer_id=tsr.trailer_id
left join {{ref('dim_date')}} as dd
on trs.dispatch_date_id=dd.id