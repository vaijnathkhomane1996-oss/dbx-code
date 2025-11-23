output "workspace_url" {
  value       = module.dbx.workspace_url
  description = "Databricks workspace URL"
}

output "workspace_id" {
  value       = module.dbx.workspace_id
  description = "Databricks workspace ID"
}

output "metastore_id" {
  value       = module.dbx.metastore_id
  description = "Unity Catalog metastore ID (null until pass-2)"
}

output "dbx_bucket_name" {
  value       = module.dbx.dbx_bucket_name
  description = "Single S3 bucket name created for Databricks"
}

output "dbx_bucket_arn" {
  value       = module.dbx.dbx_bucket_arn
  description = "Single S3 bucket ARN created for Databricks"
}

