locals {
  github_issuer         = "https://token.actions.githubusercontent.com"
  github_subject_prefix = "repo:samyounes@231903500/snowflake-sandbox@1508559250"
  oidc_audience         = "jzwaadz-tu26114.snowflakecomputing.com"
}

# One deploy user per environment. Only GitHub jobs running in the matching
# GitHub environment (staging / prod) can log in as it.
resource "snowflake_service_user" "github_deployer" {
  for_each                       = var.environments
  name                           = "SVC_GHA_${each.key}"
  default_role                   = snowflake_account_role.dcm_deployer[each.key].name
  default_secondary_roles_option = "NONE"
  comment                        = "GitHub Actions: deploys to ${each.key}. Managed by Terraform."

  default_workload_identity {
    oidc {
      issuer             = local.github_issuer
      subject            = "${local.github_subject_prefix}:environment:${lower(each.key)}"
      oidc_audience_list = [local.oidc_audience]
    }
  }
}
