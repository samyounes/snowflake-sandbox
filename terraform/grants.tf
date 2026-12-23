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
