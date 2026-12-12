{{config(materialized='table',unique_key='city_key',on_schema_change='append_new_columns')}}



with cte as (select distinct city_name
from {{ref('raw_state_city')}}
union all
select 'unknown')
select 
    {{dbt_utils.generate_surrogate_key(['city_name'])}} as city_key,
    *
from cte