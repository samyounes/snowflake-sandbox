# one set of roles per environment, so staging can never touch prod
resource "snowflake_account_role" "dcm_deployer" {
  for_each = var.environments
  name     = "DCM_DEPLOYER_${each.key}"
  comment  = "Deploys the ${each.key} DCM project. Managed by Terraform"
}

resource "snowflake_account_role" "transformer" {
  for_each = var.environments
  name     = "TRANSFORMER_${each.key}"
  comment  = "Runs dbt in ${each.key}. Managed by Terraform."
}

resource "snowflake_account_role" "reporter" {
  for_each = var.environments
  name     = "REPORTER_${each.key}"
  comment  = "Read-only access to ${each.key} analytics. Managed by Terraform."
}

# Roles shared across environments
resource "snowflake_account_role" "dcm_planner" {
  name    = "DCM_PLANNER"
  comment = "Previews DCM changes in pull requests. Managed by Terraform."
}

resource "snowflake_account_role" "ci_runner" {
  name    = "CI_RUNNER"
  comment = "Builds dbt in throwaway pull request databases. Managed by Terraform."
}

resource "snowflake_account_role" "developer" {
  name    = "DEVELOPER"
  comment = "Personal dbt development. Managed by Terraform."
}

# Role hierarchy: REPORTER -> TRANSFORMER -> DCM_DEPLOYER -> SYSADMIN
resource "snowflake_grant_account_role" "reporter_to_transformer" {
  for_each         = var.environments
  role_name        = snowflake_account_role.reporter[each.key].name
  parent_role_name = snowflake_account_role.transformer[each.key].name
}

resource "snowflake_grant_account_role" "transformer_to_deployer" {
  for_each         = var.environments
  role_name        = snowflake_account_role.transformer[each.key].name
  parent_role_name = snowflake_account_role.dcm_deployer[each.key].name
}

resource "snowflake_grant_account_role" "deployer_to_sysadmin" {
  for_each         = var.environments
  role_name        = snowflake_account_role.dcm_deployer[each.key].name
  parent_role_name = "SYSADMIN"
}

resource "snowflake_grant_account_role" "shared_to_sysadmin" {
  for_each = {
    dcm_planner = snowflake_account_role.dcm_planner.name
    ci_runner   = snowflake_account_role.ci_runner.name
    developer   = snowflake_account_role.developer.name
  }
  role_name        = each.value
  parent_role_name = "SYSADMIN"
}
