{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='safety_incident_key',
         on_schema_change='append_new_columns')}}


with src as (select distinct incident_id,  
                incident_date,
                incident_type,
                location_city,
                location_state,
                at_fault_flag,
                injury_flag,
                vehicle_damage_cost,
                cargo_damage_cost,
                claim_amount,
                preventable_flag,
                description

from {{ref('stg_safety_incidents')}}
union all 
select 'unknown',
        NULL,
       'unknown',
        'unknown',
        'unknown',
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        'unknown')
select 
    {{dbt_utils.generate_surrogate_key(['incident_id'])}} as safety_incident_key,
    *
FROM src