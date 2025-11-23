########################################
# Identity
########################################

variable "region" {
  description = "AWS region (e.g. us-east-1)"
  type        = string
}

variable "product_name" {
  description = "Product name (e.g. damage-prevention)"
  type        = string
}

variable "service" {
  description = "Service name (e.g. databricks)"
  type        = string
}

variable "environment" {
  description = "Environment (intg, stag, prod, demo)"
  type        = string
}

########################################
# Databricks workspace API auth
########################################

variable "databricks_host" {
  description = "Databricks workspace host URL (e.g. https://xxx.cloud.databricks.com)"
  type        = string
}

variable "databricks_token" {
  description = "Databricks Personal Access Token"
  type        = string
  sensitive   = true
}

########################################
# Databricks Account / MWS IDs
########################################

variable "databricks_account_id" {
  description = "Databricks Account ID (MWS / Accounts API)"
  type        = string
}

variable "mws_credentials_id" {
  description = "MWS credentials object ID"
  type        = string
}

variable "mws_storage_config_id" {
  description = "MWS storage configuration object ID"
  type        = string
}

variable "mws_network_id" {
  description = "MWS network object ID"
  type        = string
}

variable "mws_private_access_settings_id" {
  description = "MWS private access settings object ID"
  type        = string
}

########################################
# Existing VPC
########################################

variable "vpc_id" {
  description = "Existing VPC ID to attach the Databricks workspace to"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Databricks compute"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs for Databricks workspace/compute"
  type        = list(string)
}

########################################
# Corporate tags (validated inside Root module)
########################################

variable "tags" {
  description = "Corporate mandatory tags (owner, env, product, service, repo, created_by, customer, region)"
  type        = map(string)
}

########################################
# Workspace + UC + Multiple Clusters + Multiple Catalogs
########################################

variable "workspace" {
  description = "Workspace + Unity Catalog + clusters + catalogs configuration"

  type = object({
    # Workspace
    workspace_name = string
    pricing_tier   = string

    # Unity Catalog
    uc_metastore_name   = string
    uc_metastore_region = string
    uc_external_prefix  = string
    uc_storage_role_arn = string

    # Clusters
    clusters = map(object({
      cluster_name  = string
      spark_version = string
      node_type_id  = string
      num_workers   = number
    }))

    # Catalogs (NEW)
    catalogs = map(object({
      name    = string
      comment = optional(string)
    }))
  })
}
