variable "db_name" {
  description = "Snowflake database name (uppercase)"
  type        = string
}

variable "warehouse" {
  description = "Snowflake virtual warehouse name"
  type        = string
  default     = "COMPUTE_WH"
}
