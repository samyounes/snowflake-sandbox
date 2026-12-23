variable "environments" {
  description = "Environments that get their own set of roles"
  type        = set(string)
  default     = ["STAGING", "PROD"]
}
