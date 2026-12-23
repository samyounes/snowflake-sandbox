terraform {
  required_version = "~> 1.17"

  cloud {
    organization = "samyounes-terraform"
    workspaces {
      name = "snowflake-account"
    }
  }

  required_providers {
    snowflake = {
      source  = "snowflakedb/snowflake"
      version = "~> 2.25"
    }
  }
}
