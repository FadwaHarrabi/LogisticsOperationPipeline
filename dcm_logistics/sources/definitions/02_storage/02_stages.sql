DEFINE STORAGE INTEGRATION s3_dms_int
TYPE =EXTERNAL_STAGE
STORAGE_PROVIDER='S3'
ENABLED= TRUE
STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::528291116602:role/FHM'
STORAGE_ALLOWED_LOCATIONS = (
    's3://logistics-operation/logistics/',
    's3://logistics-operation/landing_zone/'
  );



DEFINE STAGE logistics.logistics.logistics_stage
URL = 's3://logistics-operation/landing_zone/'
STORAGE_INTEGRATION=s3_dms_int
FILE_FORMAT = logistics. logistics.dms_csv_ff;

