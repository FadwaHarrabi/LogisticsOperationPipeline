-- ============================================================
-- DCM PROJECT GRANTS FOR DBT_ROLE (Executed by ACCOUNTADMIN)
-- ============================================================

-- 1. Warehouse usage (only USAGE and OPERATE to run queries, no MODIFY/OWNERSHIP)
GRANT USAGE, OPERATE ON WAREHOUSE dbt_wh TO ROLE dbt_role;

-- 2. Database access
GRANT USAGE ON DATABASE logistics TO ROLE dbt_role;

-- 3. Raw source schema (Read-only + Truncate if needed for staging/incremental loads)
GRANT USAGE ON SCHEMA logistics.logistics TO ROLE dbt_role;
GRANT SELECT, TRUNCATE ON ALL TABLES IN SCHEMA logistics.logistics TO ROLE dbt_role;
GRANT SELECT, TRUNCATE ON FUTURE TABLES IN SCHEMA logistics.logistics TO ROLE dbt_role;
GRANT SELECT ON ALL VIEWS IN SCHEMA logistics.logistics TO ROLE dbt_role;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA logistics.logistics TO ROLE dbt_role;

-- 4. dbt target schemas (Full object creation & manipulation for models, seeds, snapshots)
GRANT USAGE, CREATE TABLE, CREATE VIEW, CREATE STAGE, CREATE FILE FORMAT, CREATE FUNCTION, CREATE PROCEDURE 
    ON SCHEMA logistics.analytics TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA logistics.analytics TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON FUTURE TABLES IN SCHEMA logistics.analytics TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON ALL VIEWS IN SCHEMA logistics.analytics TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON FUTURE VIEWS IN SCHEMA logistics.analytics TO ROLE dbt_role;

GRANT USAGE, CREATE TABLE, CREATE VIEW 
    ON SCHEMA logistics.seeds TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA logistics.seeds TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON FUTURE TABLES IN SCHEMA logistics.seeds TO ROLE dbt_role;

GRANT USAGE, CREATE TABLE, CREATE VIEW 
    ON SCHEMA logistics.snapshots TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA logistics.snapshots TO ROLE dbt_role;
GRANT ALL PRIVILEGES ON FUTURE TABLES IN SCHEMA logistics.snapshots TO ROLE dbt_role;
