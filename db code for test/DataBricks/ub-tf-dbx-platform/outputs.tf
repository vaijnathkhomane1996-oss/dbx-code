output "s3_bucket_name" {
  value       = module.ub_tf_aws_s3.bucket_id
  description = "Shared artifacts/logs S3 bucket"
}

output "workspace_url" {
  value       = module.workspace.workspace_url
  description = "Databricks workspace URL"
}

output "metastore_id" {
  value       = module.unitycatalog.metastore_id
  description = "Databricks Unity Catalog metastore ID"
}

output "cluster_ids" {
  value = {
    for k, v in module.cluster :
    k => v.cluster_id
  }
  description = "Map of Databricks cluster IDs"
}
