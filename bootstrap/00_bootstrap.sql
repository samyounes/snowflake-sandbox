-- Objects Terraform cannot, or must not, manage itself.
-- Run once, re-runnable: snow sql -c sandbox --role ACCOUNTADMIN -f bootstrap/00_bootstrap.sql
USE ROLE ACCOUNTADMIN;

-- Cost guard. Only ACCOUNTADMIN can create resource monitors.
CREATE RESOURCE MONITOR IF NOT EXISTS RM_ACCOUNT_MONTHLY
  WITH CREDIT_QUOTA = 20
       FREQUENCY = MONTHLY
       START_TIMESTAMP = IMMEDIATELY
  TRIGGERS ON 75 PERCENT DO NOTIFY
           ON 100 PERCENT DO SUSPEND
           ON 110 PERCENT DO SUSPEND_IMMEDIATE;
ALTER ACCOUNT SET RESOURCE_MONITOR = RM_ACCOUNT_MONTHLY;

-- Terraform's apply role
CREATE ROLE IF NOT EXISTS TF_ADMIN
  COMMENT = 'Terraform apply. Owned by bootstrap, not by Terraform.';
GRANT CREATE USER, CREATE ROLE, CREATE DATABASE, MANAGE GRANTS ON ACCOUNT TO ROLE TF_ADMIN;
-- SECURITYADMIN already has the first three and MANAGE GRANTS; parenting here keeps
-- Terraform-owned objects visible to admins without giving SYSADMIN grant powers.
GRANT ROLE TF_ADMIN TO ROLE SECURITYADMIN;

-- Read-only role for terraform plan in pull requests. Starts empty on purpose.
CREATE ROLE IF NOT EXISTS TF_PLANNER
  COMMENT = 'Terraform plan in PRs. Read-only.';
GRANT ROLE TF_PLANNER TO ROLE TF_ADMIN;

-- Identity for terraform apply: only jobs running in GitHub environment "account"
CREATE USER IF NOT EXISTS SVC_GHA_TERRAFORM
  TYPE = SERVICE
  DEFAULT_ROLE = TF_ADMIN
  WORKLOAD_IDENTITY = (
    TYPE = OIDC
    ISSUER = 'https://token.actions.githubusercontent.com'
    SUBJECT = 'repo:samyounes@231903500/snowflake-sandbox@1508559250:environment:account'
    OIDC_AUDIENCE_LIST = ('jzwaadz-tu26114.snowflakecomputing.com')
  )
  COMMENT = 'GitHub Actions: terraform apply. Created by bootstrap/00_bootstrap.sql';
GRANT ROLE TF_ADMIN TO USER SVC_GHA_TERRAFORM;

-- Identity for pull request jobs: plan and read only
CREATE USER IF NOT EXISTS SVC_GHA_PR
  TYPE = SERVICE
  DEFAULT_ROLE = TF_PLANNER
  WORKLOAD_IDENTITY = (
    TYPE = OIDC
    ISSUER = 'https://token.actions.githubusercontent.com'
    SUBJECT = 'repo:samyounes@231903500/snowflake-sandbox@1508559250:pull_request'
    OIDC_AUDIENCE_LIST = ('jzwaadz-tu26114.snowflakecomputing.com')
  )
  COMMENT = 'GitHub Actions: PR checks. Created by bootstrap/00_bootstrap.sql';
GRANT ROLE TF_PLANNER TO USER SVC_GHA_PR;
