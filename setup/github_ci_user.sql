USE ROLE ACCOUNTADMIN;

CREATE USER IF NOT EXISTS github_ci TYPE = SERVICE;

ALTER USER github_ci SET
  DEFAULT_ROLE = ACCOUNTADMIN
  WORKLOAD_IDENTITY = (
    TYPE = OIDC
    ISSUER = 'https://token.actions.githubusercontent.com'
    SUBJECT = 'repo:FadwaHarrabi/LogisticsOperationPipeline:environment:DEV'
  );

GRANT ROLE ACCOUNTADMIN TO USER github_ci;