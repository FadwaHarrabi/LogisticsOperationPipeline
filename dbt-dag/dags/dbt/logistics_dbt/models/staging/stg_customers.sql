{{ config(materialized='table') }}

-- Cleans customer account and contract data; calculates tenure from the contract start date.
SELECT 
    CAST(customer_id AS VARCHAR(255)) AS customer_id,
    CAST(customer_name AS VARCHAR(255)) AS customer_name,
    CAST(customer_type AS VARCHAR(255)) AS customer_type,
    CAST(credit_terms_days AS INTEGER) AS credit_terms_days,
    CAST(primary_freight_type AS VARCHAR(255))  AS primary_freight_type,
    account_status,
    CAST(contract_start_date AS DATE) AS contract_start_date,
    CASE 
        WHEN contract_start_date IS NULL THEN NULL
        ELSE datediff('YEAR', contract_start_date, CURRENT_DATE)
    END AS customer_tenure_years,
    annual_revenue_potential,
FROM {{source('logistics', 'customers')}}