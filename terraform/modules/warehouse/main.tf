terraform {
  required_providers {
    snowflake = {
      source  = "snowflakedb/snowflake"
      version = "~> 0.96"
    }
  }
}

resource "snowflake_database" "lakehouse" {
  name    = var.db_name
  comment = "Lakehouse database managed by Terraform"
}

resource "snowflake_schema" "bronze" {
  database = snowflake_database.lakehouse.name
  name     = "BRONZE"
  comment  = "Raw data: typed columns, no business logic"
}

resource "snowflake_schema" "silver" {
  database = snowflake_database.lakehouse.name
  name     = "SILVER"
  comment  = "Cleaned, validated, enriched data"
}

resource "snowflake_schema" "gold" {
  database = snowflake_database.lakehouse.name
  name     = "GOLD"
  comment  = "Aggregated, analytics-ready tables"
}

resource "snowflake_warehouse" "compute" {
  name           = var.warehouse
  warehouse_size = "X-SMALL"
  auto_suspend   = 60
  auto_resume    = true
  comment        = "Managed by Terraform"
}

output "database_name" {
  value = snowflake_database.lakehouse.name
}