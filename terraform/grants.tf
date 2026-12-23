# Who gets which role

resource "snowflake_grant_account_role" "deployer_to_github_user" {
  for_each  = var.environments
  role_name = snowflake_account_role.dcm_deployer[each.key].name
  user_name = snowflake_service_user.github_deployer[each.key].name
}

# SVC_GHA_PR is created by bootstrap, so it is referenced by name, not managed here.
resource "snowflake_grant_account_role" "pr_user" {
  for_each = {
    dcm_planner = snowflake_account_role.dcm_planner.name
    ci_runner   = snowflake_account_role.ci_runner.name
  }
  role_name = each.value
  user_name = "SVC_GHA_PR"
}

resource "snowflake_grant_account_role" "developer" {
  for_each  = var.developers
  role_name = snowflake_account_role.developer.name
  user_name = each.key
}


# Account-wide permissions

resource "snowflake_grant_privileges_to_account_role" "deployer_account" {
  for_each          = var.environments
  account_role_name = snowflake_account_role.dcm_deployer[each.key].name
  privileges        = ["CREATE DATABASE", "CREATE WAREHOUSE", "EXECUTE TASK", "EXECUTE MANAGED TASK"]
  on_account        = true
}

resource "snowflake_grant_privileges_to_account_role" "ci_runner_account" {
  account_role_name = snowflake_account_role.ci_runner.name
  privileges        = ["CREATE DATABASE"]
  on_account        = true
}

# Access to PLATFORM.DCM and WH_DEPLOY

resource "snowflake_grant_privileges_to_account_role" "deployer_platform_db" {
  for_each          = var.environments
  account_role_name = snowflake_account_role.dcm_deployer[each.key].name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.platform.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "deployer_dcm_schema" {
  for_each          = var.environments
  account_role_name = snowflake_account_role.dcm_deployer[each.key].name
  privileges        = ["USAGE", "CREATE DCM PROJECT", "CREATE STAGE"]
  on_schema {
    schema_name = snowflake_schema.dcm.fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "deployer_warehouse" {
  for_each          = var.environments
  account_role_name = snowflake_account_role.dcm_deployer[each.key].name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.deploy.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "planner_platform_db" {
  account_role_name = snowflake_account_role.dcm_planner.name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.platform.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "planner_dcm_schema" {
  account_role_name = snowflake_account_role.dcm_planner.name
  privileges        = ["USAGE", "CREATE STAGE"]
  on_schema {
    schema_name = snowflake_schema.dcm.fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "planner_warehouse" {
  account_role_name = snowflake_account_role.dcm_planner.name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.deploy.name
  }
}
