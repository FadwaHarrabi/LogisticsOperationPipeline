{{config(materialized='incremental',
         incremental_strategy='merge',
         unique_key='trailer_key',
         on_schema_change='append_new_columns')}}

WITH SRC AS (
SELECT  DISTINCT
     trailer_id,
     trailer_number,
     trailer_type,
     length_feet,
     model_year,
     vin,
     acquisition_date,
     status,
     current_location
from {{ ref('stg_trailers') }}

union all

SELECT
    'unknown',
    NULL,
    'unknown',
    NULL,
    NULL,
    'unknown',
    NULL,
    'unknown',
    'unknown')

SELECT 
    {{dbt_utils.generate_surrogate_key(['trailer_id'])}} AS trailer_key,
    *
FROM SRC