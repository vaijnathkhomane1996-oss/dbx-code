output "workspace_id" {
  description = "Databricks workspace ID."
  value       = module.aws_workspace.workspace_id
}

output "workspace_url" {
  description = "Databricks workspace URL."
  value       = module.aws_workspace.workspace_url
}
