
locals {
  name_final = lower("${var.product_name}-dashboard-${var.environment}-${var.region}")
}

# No provider blocks here.
module "ub-tf-aws-cluster" {
  source = "git::https://github.com/databricks/terraform-databricks-examples.git//modules/databricks-department-clusters?ref=v0.2.28"
  cluster_name  = local.name_final
  tags          = var.tags             
  department = var.department
  group_name = var.group_name

}

