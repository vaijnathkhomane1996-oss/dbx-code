module "dbx" {
  # Repo B source (pin to your org/ref)
  source = "git::ssh://git@github.com/your-org/ub-tf-dbx.git?ref=v0.2.0"

  # Core
  project = var.project
  env     = var.env
  region  = var.region
  tags    = var.tags

  # Existing VPC (reference only)
  vpc_id             = var.vpc_id
  private_subnet_ids = var.private_subnet_ids
  security_group_ids = var.security_group_ids

  # S3 (one bucket to be created by Repo B)
  root_bucket_name = var.root_bucket_name

  # MWS objects
  databricks_account_id      = var.databricks_account_id
  credentials_id             = var.credentials_id
  storage_configuration_id   = var.storage_configuration_id
  network_id                 = var.network_id
  private_access_settings_id = var.private_access_settings_id

  # UC
  metastore_name      = var.metastore_name
  metastore_region    = var.metastore_region
  uc_external_bucket  = var.uc_external_bucket
  uc_external_prefix  = var.uc_external_prefix
  uc_storage_role_arn = var.uc_storage_role_arn

  # Cluster
  cluster_name  = var.cluster_name
  spark_version = var.spark_version
  node_type_id  = var.node_type_id
  num_workers   = var.num_workers

  # Two-pass
  workspace_url = var.workspace_url
  workspace_pat = var.workspace_pat

  providers = {
    aws            = aws
    databricks.mws = databricks.mws
    # PASS-2 ONLY: add this line after uncommenting workspace provider in provider.tf
    # databricks.workspace = databricks.workspace
  }
}

