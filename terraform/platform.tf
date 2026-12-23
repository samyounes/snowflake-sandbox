# Plumbing DCM needs before it can run: a place for its project objects and a warehouse.

resource "snowflake_database" "platform" {
  name    = "PLATFORM"
  comment = "Holds the DCM project objects. Managed by Terraform."
}

resource "snowflake_schema" "dcm" {
  database = snowflake_database.platform.name
  name     = "DCM"
  comment  = "DCM project objects, one per environment. Managed by Terraform."
}

resource "snowflake_warehouse" "deploy" {
  name                         = "WH_DEPLOY"
  warehouse_size               = "XSMALL"
  auto_suspend                 = 60
  auto_resume                  = "true"
  initially_suspended          = true
  statement_timeout_in_seconds = 900
  comment                      = "Runs DCM plan and deploy in pipelines. Managed by Terraform."
}
