variable "aws_region" {
  description = "AWS region for S3 bucket"
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project prefix used in resource names"
  default     = "lakehouse"
}

variable "environment" {
  description = "dev | staging | prod"
  default     = "dev"
}

variable "snowflake_account" {
  description = "Snowflake account identifier, e.g. xy12345.us-east-1"
}

variable "snowflake_user" {
  description = "Snowflake service user name"
}

variable "snowflake_password" {
  description = "Snowflake service user password"
  sensitive   = true
}

variable "snowflake_warehouse" {
  description = "Snowflake virtual warehouse name"
  default     = "COMPUTE_WH"
}

variable "snowflake_org" {
  description = "Snowflake organization name (from your URL: rdhkrpg)"
  default     = "rdhkrpg"
}