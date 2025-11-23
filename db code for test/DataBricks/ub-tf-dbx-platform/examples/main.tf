module "dbx_platform" {
  # Root module (Repo 1) – adjust path if needed
  source = "git::https://github.com/databricks/terraform-databricks-examples.git//modules/aws-databricks-workspace?ref=main"

  product_name = var.product_name
  service      = var.service
  environment  = var.environment
  region       = var.region

  # Databricks Account / MWS
  databricks_account_id          = var.databricks_account_id
  mws_credentials_id             = var.mws_credentials_id
  mws_storage_config_id          = var.mws_storage_config_id
  mws_network_id                 = var.mws_network_id
  mws_private_access_settings_id = var.mws_private_access_settings_id

  # Existing VPC
  vpc_id             = var.vpc_id
  private_subnet_ids = var.private_subnet_ids
  security_group_ids = var.security_group_ids

  # Tags + workspace (UC + clusters + catalogs)
  tags      = var.tags
  workspace = var.workspace
}
