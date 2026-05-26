output "raw_bucket_name" {
  description = "Name of the S3 raw landing bucket"
  value       = module.storage.bucket_name
}

output "snowflake_database" {
  description = "Snowflake database created by Terraform"
  value       = module.warehouse.database_name
}
