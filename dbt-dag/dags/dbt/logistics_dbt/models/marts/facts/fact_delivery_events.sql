{{config(materialized='table')}}

select de.event_id,
       coalesce(det.delivery_event_key, det_unknown.delivery_event_key) as delivery_event_key,
       coalesce(dl.load_key, dl_unknown.load_key) as load_key,
       coalesce(dt.trips_key, dt_unknown.trips_key) as trips_key,
       coalesce(df.facility_key, df_unknown.facility_key) as facility_key,
       dd.Id as IdDate,
       coalesce(dc.city_key, dc_unknown.city_key) as city_key,
       coalesce(ds.state_key, ds_unknown.state_key) as state_key,
       de.scheduled_datetime,
       de.detention_minutes,
       de.on_time_flag
from {{ ref('delivery_events') }} de
left join {{ref('dim_delivery_event_type')}} det
on de.event_type = det.event_type
left join {{ref('dim_delivery_event_type')}} det_unknown
on det_unknown.event_type = 'unknown'
left join {{ref('dim_loads')}} as dl
on de.load_id = dl.load_id
left join {{ref('dim_loads')}} as dl_unknown
on dl_unknown.load_id = 'unknown'
left join {{ref('dim_trips')}} as dt
on de.trip_id = dt.trip_id
left join {{ref('dim_trips')}} as dt_unknown
on dt_unknown.trip_id = 'unknown'
left join {{ref('dim_facilities')}} as df
on de.facility_id = df.facility_id
left join {{ref('dim_facilities')}} as df_unknown
on df_unknown.facility_id = 'unknown'
left join {{ref('dim_date')}} as dd
on de.actual_datetime_id = dd.id
left join {{ref('dim_city')}} as dc
on de.location_city = dc.city_name
left join {{ref('dim_city')}} as dc_unknown
on dc_unknown.city_name = 'unknown'
left join {{ref('dim_state')}} as ds
on de.location_state = ds.state_name
left join {{ref('dim_state')}} as ds_unknown
on ds_unknown.state_name = 'unknown'