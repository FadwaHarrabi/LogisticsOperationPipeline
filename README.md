# Logistics Operations Data Platform

This repository contains sample logistics source data and several data-platform implementations: Snowflake stages and tables, dbt transformations orchestrated by Airflow, and a Snowflake DCM project deployed with GitHub Actions. The AWS Glue and Athena steps below describe how to add an AWS data lake in front of those existing consumers; AWS Glue/Athena resources are not currently provisioned by this repository.

## End-to-end architecture

![End-to-end logistics data architecture showing AWS S3, Glue and Athena, plus Snowflake, dbt, Airflow, and DCM CI/CD](./Assets/logistics_data_architecture.svg)

*AWS Glue/Athena are documented as an extension and need to be provisioned. The Snowflake, dbt/Airflow, and DCM components are represented by repository configuration.*

The Glue/Athena and Snowflake paths are separate consumers of the S3 landing data. The current DCM stage is configured for the `landing_zone/` prefix. `ExternalStage/Ext_stage.sql` is an older, separate example that uses `logistics/`; choose one prefix for your deployment and update the corresponding stage/copy commands consistently.

## Repository map

| Path | Purpose |
| --- | --- |
| `Data/` | Fourteen CSV source datasets for customers, fleet, loads, trips, operations, and monthly metrics. |
| `DATABASE_SCHEMA.txt` | Business entities, key relationships, and example analytics use cases. |
| `dcm_logistics/` | Snowflake DCM project definitions, setup/data-loading scripts, and DEV target manifest. |
| `.github/workflows/dcm.yml` | Plans DCM changes for pull requests; deploys on pushes to `main`. |
| `dbt-dag/` | Airflow/Cosmos DAG and Snowflake dbt project. |
| `ExternalStage/` | Standalone Snowflake external-stage/table/load SQL examples. |
| `InternalStage/` | Alternative Snowflake internal-stage and load SQL examples. |
| `minio-tf/` | Terraform example for a local MinIO S3-compatible bucket; it does not provision AWS S3. |
| `json_to_csv_convert.py` | Converts `Data/US_States_and_Cities.json` into `raw_state_city.csv` in the current working directory. |

### Source datasets

The CSVs are `customers`, `delivery_events`, `driver_monthly_metrics`, `drivers`, `facilities`, `fuel_purchases`, `loads`, `maintenance_records`, `routes`, `safety_incidents`, `trailers`, `trips`, `truck_utilization_metrics`, and `trucks`. The relationship and grain overview is in [`DATABASE_SCHEMA.txt`](./DATABASE_SCHEMA.txt).

## 1. Prepare AWS access and S3

Use an AWS account and region approved for your environment. The bucket name in this guide is a placeholder: S3 bucket names are globally unique. For the existing DCM setup, set the bucket name to the value configured by your administrator and keep `landing_zone/` as the prefix unless you also update the Snowflake stage.

1. Create a private S3 bucket. Keep S3 Block Public Access enabled, enable default encryption, and consider bucket versioning and lifecycle rules for your retention needs.
2. Provide upload access through AWS IAM Identity Center/assumed role where possible. Scope upload permission to the landing prefix only. If your organization requires an IAM user, use a dedicated user with no console password, issue short-lived/rotated credentials where possible, and never commit its access keys.
3. Give the AWS Glue crawler its own service role. It needs permission to read the selected S3 prefix and write/read the Glue Data Catalog; do not reuse a human uploader's credentials.
4. Configure Snowflake's S3 storage integration role separately (see [Snowflake setup](#5-load-the-same-s3-data-into-snowflake)). It is not the AWS CLI uploader identity or Glue crawler role.

Example minimum permissions for a dedicated uploader policy (replace the bucket name and prefix; attach to the intended IAM principal):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::YOUR_BUCKET",
      "Condition": {
        "StringLike": {
          "s3:prefix": ["landing_zone", "landing_zone/*"]
        }
      }
    },
    {
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:AbortMultipartUpload"],
      "Resource": "arn:aws:s3:::YOUR_BUCKET/landing_zone/*"
    }
  ]
}
```

For access from a workstation, configure the AWS CLI with your organization's SSO profile (or its approved role-based credential process):

```powershell
aws configure sso --profile logistics-upload
aws sso login --profile logistics-upload
aws sts get-caller-identity --profile logistics-upload
```

Confirm that the returned identity is the intended role before uploading. Avoid `aws configure` with long-lived access keys when SSO/role credentials are available.

## 2. Upload source CSVs with AWS CLI

The DCM loading script expects each CSV under a folder named for its table, such as `landing_zone/drivers/drivers.csv`. From the repository root, upload each CSV into that layout:

```powershell
Get-ChildItem .\Data -Filter *.csv | ForEach-Object {
    $key = "s3://YOUR_BUCKET/landing_zone/$($_.BaseName)/$($_.Name)"
    aws s3 cp $_.FullName $key --profile logistics-upload
    if ($LASTEXITCODE -ne 0) { throw "Upload failed: $($_.Name)" }
}
```

Verify the uploaded objects:

```powershell
aws s3 ls s3://YOUR_BUCKET/landing_zone/ --recursive --profile logistics-upload
```

If you instead upload all CSVs directly to one folder, update the DCM/Snowflake load paths and configure the Glue crawler to correctly group files with different schemas. Per-dataset folders are easier to catalog and match the current DCM `COPY INTO` paths.

## 3. Catalog S3 files with AWS Glue

In the AWS Glue console:

1. Create or select a Glue database, for example `logistics_landing`.
2. Create a crawler using the Glue service role from the AWS setup section. Add `s3://YOUR_BUCKET/landing_zone/` as its data source.
3. Choose the database above as the crawler output, review table grouping settings, then run the crawler.
4. Confirm the crawler created a table for each dataset and that each table has the expected columns, header handling, and data types. Correct the schema/CSV classifier or use explicit Glue tables if inference is inaccurate.
5. Re-run the crawler after adding or changing files/schemas. Crawlers update the catalog; they do not clean, transform, or copy data.

The S3 directory names become the basis for catalog table names, typically normalized to lowercase/underscores. Check the actual names generated by Glue before using the Athena examples.

## 4. Explore data with Amazon Athena

In Athena, select the Glue database and configure a query-result location such as `s3://YOUR_BUCKET/athena-results/`. Keep query results private and grant Athena's execution role the required read access to the source prefix and write/read access to the results prefix.

Example queries (replace the database/table names if Glue generated different names):

```sql
SHOW TABLES IN logistics_landing;

SELECT *
FROM logistics_landing.trips
LIMIT 20;

SELECT load_status, COUNT(*) AS load_count, SUM(revenue) AS total_revenue
FROM logistics_landing.loads
GROUP BY load_status
ORDER BY total_revenue DESC;

SELECT driver_id, AVG(average_mpg) AS avg_mpg, SUM(total_miles) AS miles
FROM logistics_landing.driver_monthly_metrics
GROUP BY driver_id
ORDER BY miles DESC
LIMIT 20;
```

Athena is useful for validating source rows and schemas before loading/transformation. It queries the files in S3 using the catalog metadata; it does not itself populate Snowflake or run dbt.

## 5. Load the same S3 data into Snowflake

The repository includes two different Snowflake ingestion approaches:

- **External S3 stage:** `dcm_logistics/sources/definitions/02_storage/02_stages.sql` defines an S3 storage integration and a `logistics_stage` for `landing_zone/`. `dcm_logistics/scripts/02_data_loading.sql` loads table-specific subfolders into the raw tables defined under `dcm_logistics/sources/definitions/03_tables/`.
- **Other SQL examples:** `ExternalStage/` includes another external-stage setup and `COPY INTO` scripts. `InternalStage/` is an alternative that stages files inside Snowflake rather than reading directly from an AWS S3 bucket.

For a role-based external stage, the high-level setup is:

1. Create/confirm the Snowflake storage integration and run `DESC INTEGRATION` to obtain Snowflake's AWS principal and external ID.
2. Create an AWS IAM role whose trust policy allows that Snowflake principal to assume the role, requiring the external ID supplied by Snowflake.
3. Attach a read-only S3 policy to that role, restricted to the bucket/prefix Snowflake must read.
4. Set the storage integration's role ARN and allowed locations to the same bucket/prefix used for upload. Update the DCM stage configuration if your bucket differs.
5. Refresh/validate the integration trust configuration, inspect the stage, then run the DCM table setup and load scripts in the intended environment.

Follow current AWS and Snowflake documentation for the exact trust-policy fields and integration commands; values are account- and integration-specific. The existing DCM stage reads from `landing_zone/`, while its load script expects subfolders such as `drivers/`, `trucks/`, and `loads/`.

## 6. Transform with dbt and Airflow

`dbt-dag/dags/dbt/logistics_dbt/` contains the dbt project. Its staging models clean source tables, intermediate models prepare operational datasets, and marts include dimensions and facts for analytics. Snapshots are defined for selected source entities, and the project also includes a state/city seed.

`dbt-dag/dags/dbt-dag.py` defines a daily Airflow DAG (`dbt_dag`) using Astronomer Cosmos and dbt-snowflake. It expects an Airflow Snowflake connection named `snow_conn`, a configured dbt profile mapping, and the dbt executable installed in the Airflow image. The Dockerfile and `requirements.txt` provide the related runtime packages. Configure credentials as Airflow connections/secrets, not in the DAG or repository.

The current project config materializes staging models and marts as tables, with schemas configured for analytics; snapshots and seeds use their own schemas. Validate the configured Snowflake database/schema and role grants in the target account before enabling the schedule.

## 7. Deploy Snowflake DCM with GitHub Actions

`.github/workflows/dcm.yml` uses the Snowflake GitHub Action and OIDC:

- Pull requests targeting `main` that change `dcm_logistics/**` or the workflow run `snow dcm plan --target DEV -x`.
- Pushes to `main` with those path changes run the plan and then `snow dcm deploy --target DEV -x`.
- The workflow uses the GitHub `DEV` environment, requests `id-token: write`, checks out repository content, and reads `SNOWFLAKE_ACCOUNT` from GitHub secrets.

Before using it, configure the `DEV` GitHub environment and the matching Snowflake OIDC trust/security integration and project access. Keep account identifiers, environment-specific values, and credentials in the appropriate GitHub/Snowflake configuration. Review DCM plans in pull requests; a push to `main` is the deployment trigger.

This workflow deploys the DCM project; it is **not** the Airflow/dbt DAG runner. The Airflow DAG is configured to run daily independently. Choose and document which process owns each production transformation to avoid overlapping deployments or loads.

## 8. Local development notes

`minio-tf/` configures a local MinIO bucket named `logistics-operation` at `localhost:9000`. It is an S3-compatible development alternative, not AWS provisioning. Review `minio-tf/variables.tf` and supply local credentials securely before applying Terraform; do not reuse repository defaults for real services.

The root `docker-compose.yml` currently contains only an `airflow` service declaration and no service configuration. The fuller Airflow project lives under `dbt-dag/`; use that project's supported local workflow and configuration rather than assuming root Compose starts the full platform.

## Security and operations checklist

- **Rotate exposed credentials before using this repository.** Legacy SQL/Terraform files currently contain literal AWS/Snowflake credentials or defaults. Treat them as compromised: revoke/rotate the affected credentials, remove hard-coded values from future changes, and use IAM roles, Snowflake integrations, environment secrets, or local ignored configuration files.
- Never commit AWS access keys, Snowflake passwords, private keys, or Terraform state containing secrets. Use least privilege and separate uploader, Glue, Snowflake, and CI identities.
- Keep S3 private, encrypt objects, and restrict both bucket and query-result access.
- Confirm bucket, prefix, Glue catalog database, Snowflake database/schema, and workflow target agree before deployment.
- Check Glue/Athena schemas and row counts, then Snowflake load history and dbt tests/models after ingestion.
- The sample datasets may contain sensitive-looking identifiers. Use approved sample data only and follow your organization's data-handling rules.
