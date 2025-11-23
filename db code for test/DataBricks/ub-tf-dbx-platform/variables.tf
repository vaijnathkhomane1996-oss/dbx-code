#############################################
# Core identity
#############################################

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

variable "region" {
  description = "AWS region"
  type        = string
}

#############################################
# Existing VPC
#############################################

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

#############################################
# Databricks Account / MWS IDs
#############################################

variable "databricks_account_id" {
  type = string
}

variable "mws_credentials_id" {
  type = string
}

variable "mws_storage_config_id" {
  type = string
}

variable "mws_network_id" {
  type = string
}

variable "mws_private_access_settings_id" {
  type = string
}

#############################################
# Workspace + UC + Multiple Clusters
#############################################

variable "workspace" {
  type = object({
    # Workspace
    workspace_name = string
    pricing_tier   = string

    # UC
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
    catalogs = map(object({
      storage_root = string

      schemas = optional(list(object({
        name    = string
        comment = optional(string)
      })), [])

      grants = optional(list(object({
        principal  = string
        privileges = list(string)
      })), [])
    }))
  })
}

#############################################
# Mandatory corporate tags
#############################################

variable "tags" {
  description = "Required corporate tags"
  type        = map(string)
  default     = {
    created_by = "terraform"
  }

  validation {
    condition     = contains(keys(var.tags), "owner")
    error_message = "'owner' tag is required."
  }

  validation {
    condition     = contains(keys(var.tags), "env")
    error_message = "'env' tag is required."
  }

  validation {
    condition     = contains(["intg", "stag", "prod", "demo"], var.tags["env"])
    error_message = "'env' must be one of intg, stag, prod, demo."
  }

  validation {
    condition     = contains(keys(var.tags), "product")
    error_message = "'product' tag is required."
  }

  validation {
    condition     = contains(keys(var.tags), "service")
    error_message = "'service' tag is required."
  }

  validation {
    condition     = contains(keys(var.tags), "repo")
    error_message = "'repo' tag is required."
  }

  validation {
    condition     = contains(keys(var.tags), "created_by")
    error_message = "'created_by' tag is required."
  }

  validation {
    condition     = contains(keys(var.tags), "customer")
    error_message = "'customer' tag is required."
  }

  validation {
    condition     = contains(keys(var.tags), "region")
    error_message = "'region' tag is required."
  }
}
