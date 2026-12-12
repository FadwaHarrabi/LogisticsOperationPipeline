{{config(materialized='table',unique_key='state_key',on_schema_change='append_new_columns')}}



with cte as (select distinct state_name
from {{ref('raw_state_city')}}
union all
select 'unknown')
select 
    {{dbt_utils.generate_surrogate_key(['state_name'])}} as state_key,
    *
from cte