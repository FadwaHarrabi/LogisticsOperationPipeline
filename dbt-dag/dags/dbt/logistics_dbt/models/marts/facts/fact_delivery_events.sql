{{config(materialized='table')}}

select de.event_id,
       det.delivery_event_key,
       dl.load_key,
       dt.trips_key,
       df.facility_key,
       dd.Id as IdDate,
       dc.city_key,
       ds.state_key,
       de.scheduled_datetime,
       de.detention_minutes,
       de.on_time_flag
from {{ ref('delivery_events') }} de
left join {{ref('dim_delivery_event_type')}} det
on de.event_type = det.event_type
left join {{ref('dim_loads')}} as dl
on de.load_id = dl.load_id
left join {{ref('dim_trips')}} as dt
on de.trip_id = dt.trip_id
left join {{ref('dim_facilities')}} as df
on de.facility_id = df.facility_id
left join {{ref('dim_date')}} as dd
on de.actual_datetime_id = dd.id
left join {{ref('dim_city')}} as dc
on de.location_city = dc.city_name
left join {{ref('dim_state')}} as ds
on de.location_state = ds.state_name