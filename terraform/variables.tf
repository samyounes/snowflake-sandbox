variable "environments" {
  description = "Environments that get their own set of roles"
  type        = set(string)
  default     = ["STAGING", "PROD"]
}

variable "developers" {
  description = "Snowflake usernames (not login names) that get the DEVELOPER role"
  type        = set(string)
  default     = ["SAM"]
}
