

# No provider blocks here.
module "ub-tf-aws-workspace" {
  source = "git::https://github.com/databricks/terraform-databricks-examples.git//modules/aws-databricks-workspace?ref=v0.2.28"

  root_storage_bucket   = var.root_storage_bucket
  cross_account_role_arn = var.cross_account_role_arn
  security_group_ids    = var.security_group_ids
  vpc_id                = var.vpc_id
  vpc_private_subnets   = var.vpc_private_subnets
  databricks_account_id = var.databricks_account_id
  workspace_name = coalesce(var.workspace_name, "${var.product_name}-dashboard-${var.environment}-${var.region}-workspace")
  tags            = var.tags
  prefix                = var.prefix                 
  region                = var.region
}
