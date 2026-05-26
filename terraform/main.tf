module "storage" {
  source      = "./modules/storage"
  bucket_name = "${var.project_name}-raw-${var.environment}"
  environment = var.environment
}

module "warehouse" {
  source    = "./modules/warehouse"
  db_name   = upper("${var.project_name}_${var.environment}")
  warehouse = var.snowflake_warehouse
}
