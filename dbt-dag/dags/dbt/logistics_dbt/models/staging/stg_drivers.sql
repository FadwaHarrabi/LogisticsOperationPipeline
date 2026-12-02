{{ config(materialized='table') }}

-- Cleans driver identity, employment, license, and experience details; derives current age.
SELECT 
      CAST(driver_id AS VARCHAR(255)) AS driver_id,
      CAST(first_name AS VARCHAR(255)) AS first_name,
      CAST(last_name AS VARCHAR(255)) AS last_name,
      CAST(CONCAT(first_name, ' ', last_name) AS VARCHAR(255)) AS full_name,
      hire_date,
      termination_date,
      CAST(license_number AS VARCHAR(255)) AS license_number,
      CAST(license_state AS VARCHAR(255)) AS license_state,
      date_of_birth,
      CAST(home_terminal AS VARCHAR(255)) AS home_terminal,
      CAST(employment_status AS VARCHAR(255)) AS employment_status,
      CAST(cdl_class AS VARCHAR(255)) AS cdl_class,
      CAST(years_experience AS INTEGER) AS years_experience,
      CASE 
        WHEN date_of_birth IS NOT NULL THEN datediff('YEAR', date_of_birth, CURRENT_DATE)
        ELSE NULL
      END AS age,

FROM {{ source('logistics', 'drivers') }}