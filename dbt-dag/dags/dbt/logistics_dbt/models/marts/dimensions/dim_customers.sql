{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='customer_key',
         on_schema_change='append_new_columns')}}


WITH src AS (
    SELECT DISTINCT
        customer_id,
        customer_name,
        customer_type,
        credit_terms_days,
        primary_freight_type,
        account_status,
        contract_start_date,
        customer_tenure_years,
        annual_revenue_potential
FROM {{ref('stg_customers')}}
union all 
select 
        'unknown',
        'Unknown',
        'Unknown',
        null::integer,
        'Unknown',
        'Unknown',
        null::date,
        null::number(18,2),
        null::number(18,2)
)
SELECT {{dbt_utils.generate_surrogate_key(['customer_id'])}} AS customer_key,
*
FROM src
