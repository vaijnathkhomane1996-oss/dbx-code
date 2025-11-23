#############################################
# Shared S3 Bucket
#############################################

module "ub_tf_aws_s3" {
  source = "git::https://github.com/urbint/ub-tf-aws-s3.git?ref=<release-tag>"

  bucket_name        = local.s3_bucket_resource_name
  environment        = var.environment
  versioning_enabled = true

  tags = local.s3_tags
}

#############################################
# Workspace
#############################################

module "workspace" {
  source = "git::https://github.com/databricks/terraform-databricks-examples.git//modules/aws-databricks-workspace?ref=main"
  
  project                    = var.product
  env                        = var.environment
  region                     = var.region
  account_id                 = var.databricks_account_id
  credentials_id             = var.mws_credentials_id
  storage_configuration_id   = var.mws_storage_config_id
  network_id                 = var.mws_network_id
  private_access_settings_id = var.mws_private_access_settings_id

  workspace_name = var.workspace.workspace_name
  pricing_tier   = var.workspace.pricing_tier

  vpc_id             = var.vpc_id
  subnet_ids         = var.private_subnet_ids
  security_group_ids = var.security_group_ids

  tags = local.common_tags
}

#############################################
# Unity Catalog
#############################################

module "unitycatalog" {
  source = "./modules/unitycatalog"

  product_name = var.product_name
  service      = var.service
  environment  = var.environment
  region       = var.region

  workspace_url = module.workspace.workspace_url

  uc_metastore_name   = var.workspace.uc_metastore_name
  uc_metastore_region = var.workspace.uc_metastore_region
  uc_external_prefix  = var.workspace.uc_external_prefix
  uc_storage_role_arn = var.workspace.uc_storage_role_arn

  tags = local.common_tags

  providers = {
    databricks = databricks
  }
}


#############################################
# Catalog
#############################################
module "catalog" {
  for_each = var.workspace.catalogs

  source = "./modules/catalog"

  # 🔹 Inputs expected by Repo A catalog module
  name         = each.key
  storage_root = each.value.storage_root
  schemas      = try(each.value.schemas, [])
  grants       = try(each.value.grants, [])

  # 🔹 Tags - same pattern as cluster
  tags = merge(
    local.common_tags,
    {
      component    = "databricks-catalog"
      catalog_name = each.key
    }
  )

  # 🔹 Force this module to use the root databricks provider
  providers = {
    databricks = databricks
  }
}

#############################################
# Clusters — multiple clusters
#############################################

module "cluster" {
  for_each = var.workspace.clusters

  source = "./modules/cluster"

  product_name = var.product_name
  service      = var.service
  environment  = var.environment
  region       = var.region

  workspace_url = module.workspace.workspace_url

  cluster_name  = each.value.cluster_name
  spark_version = each.value.spark_version
  node_type_id  = each.value.node_type_id
  num_workers   = each.value.num_workers

  tags = merge(
    local.common_tags,
    {
      component    = "databricks-cluster"
      cluster_name = each.value.cluster_name
    }
  )


  

  providers = {
    databricks = databricks
  }
}
