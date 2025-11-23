########################################
# Global naming / context
########################################

variable "project" {
  description = "Project or product name (used for naming)."
  type        = string
  default     = "data-platform"
  validation {
    condition     = length(trim(var.project)) > 0
    error_message = "project cannot be empty."
  }
}

variable "env" {
  description = "Environment name (e.g., integration, staging, prod)."
  type        = string
  default     = "prod"
  validation {
    condition     = contains(["integration", "staging", "prod", "intg"], lower(var.env))
    error_message = "env must be one of: integration, staging, prod, intg."
  }
}

variable "region" {
  description = "AWS region to deploy resources (e.g., us-east-1)."
  type        = string
  default     = "us-east-1"
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-\\d$", var.region))
    error_message = "region must look like a valid AWS region, e.g., us-east-1."
  }
}

# Mandatory tags across all resources
variable "tags" {
  description = "A map of tags to assign to all resources. Required tags: owner, env, product, service, repo, created_by, customer, region."
  type        = map(string)
  default     = {
    created_by = "terraform"
  }

  validation {
    condition     = contains(keys(var.tags), "owner")
    error_message = "The 'owner' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(keys(var.tags), "env")
    error_message = "The 'env' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(["intg", "stag", "prod", "demo"], var.tags["env"])
    error_message = "The 'env' tag value must be one of: intg, stag, prod, demo."
  }

  validation {
    condition     = contains(keys(var.tags), "product")
    error_message = "The 'product' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(keys(var.tags), "service")
    error_message = "The 'service' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(keys(var.tags), "repo")
    error_message = "The 'repo' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(keys(var.tags), "created_by")
    error_message = "The 'created_by' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(keys(var.tags), "customer")
    error_message = "The 'customer' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = contains(keys(var.tags), "region")
    error_message = "The 'region' tag is mandatory and must be provided in the tags variable."
  }

  validation {
    condition     = alltrue([for k, v in var.tags : can(regex("^[a-zA-Z0-9_\\-:]+$", k))])
    error_message = "Tag keys must contain only letters, numbers, underscores, hyphens, and colons."
  }

  validation {
    condition     = alltrue([for k, v in var.tags : length(k) >= 1 && length(k) <= 128])
    error_message = "Tag keys must be between 1 and 128 characters long."
  }

  validation {
    condition     = alltrue([for k, v in var.tags : length(v) >= 0 && length(v) <= 256])
    error_message = "Tag values must be between 0 and 256 characters long."
  }

  validation {
    condition     = alltrue([for k, v in var.tags : k != "aws:" && k != "Name"])
    error_message = "Tag keys cannot start with 'aws:' or be 'Name' as these are reserved."
  }
}

########################################
# Existing VPC (pre-created)
########################################

variable "vpc_id" {
  description = "VPC ID to attach the Databricks workspace to."
  type        = string
  default     = "vpc-0123456789abcdef0"
  validation {
    condition     = can(regex("^vpc-([0-9a-f]{8}|[0-9a-f]{17})$", var.vpc_id))
    error_message = "vpc_id must be a valid VPC ID (e.g., vpc-abc12345 or vpc-0123456789abcdef0)."
  }
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Databricks workspace (at least two preferred)."
  type        = list(string)
  default     = ["subnet-aaaa", "subnet-bbbb"]
  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Provide at least two private_subnet_ids."
  }
}

variable "security_group_ids" {
  description = "Security group IDs to associate with the workspace."
  type        = list(string)
  default     = ["sg-1111aaaa"]
  validation {
    condition     = length(var.security_group_ids) >= 1
    error_message = "Provide at least one security_group_id."
  }
}

########################################
# S3 (created via pre-built module)
########################################

variable "root_bucket_name" {
  description = "Name of the Databricks root (workspace) bucket to create/use."
  type        = string
  default     = "my-company-dbx-root-prod"
  validation {
    condition     = can(regex("^[a-z0-9.-]{3,63}$", var.root_bucket_name))
    error_message = "root_bucket_name must be a valid S3 bucket name."
  }
}

variable "logs_bucket_name" {
  description = "Name of the S3 logs bucket to create/use (for audit/logs)."
  type        = string
  default     = "my-company-dbx-logs-prod"
  validation {
    condition     = can(regex("^[a-z0-9.-]{3,63}$", var.logs_bucket_name))
    error_message = "logs_bucket_name must be a valid S3 bucket name."
  }
}

########################################
# Databricks Account (MWS) provider auth
########################################

variable "databricks_account_id" {
  description = "Databricks Account ID (for MWS / Account Console)."
  type        = string
  default     = "1234567890123456"
  validation {
    condition     = length(trim(var.databricks_account_id)) > 0
    error_message = "databricks_account_id cannot be empty."
  }
}

variable "databricks_username" {
  description = "Databricks account username (for basic auth to Account Console)."
  type        = string
  default     = "john.doe@example.com"
  validation {
    condition     = length(trim(var.databricks_username)) > 0
    error_message = "databricks_username cannot be empty."
  }
}

variable "databricks_password" {
  description = "Databricks account password (for basic auth to Account Console)."
  type        = string
  sensitive   = true
  validation {
    condition     = length(trim(var.databricks_password)) > 0
    error_message = "databricks_password cannot be empty."
  }
}

########################################
# Databricks MWS object IDs (pre-created)
########################################

variable "private_access_settings_id" {
  description = "Private Access Settings ID from Databricks account."
  type        = string
  default     = "pas-abc123"
}

variable "credentials_id" {
  description = "Credentials ID (cross-account role) in Databricks account."
  type        = string
  default     = "cred-abc123"
}

variable "storage_configuration_id" {
  description = "Storage configuration ID in Databricks account."
  type        = string
  default     = "sc-abc123"
}

variable "network_id" {
  description = "Databricks MWS network ID (workspace VPC attachment)."
  type        = string
  default     = "net-abc123"
}

########################################
# (Optional) Workspace preferences
########################################

variable "workspace_name" {
  description = "Optional explicit workspace name (defaults from naming convention)."
  type        = string
  default     = null
}

variable "deployment_name" {
  description = "Optional deployment name suffix (defaults from naming convention)."
  type        = string
  default     = null
}

variable "pricing_tier" {
  description = "Databricks pricing tier."
  type        = string
  default     = "premium"
  validation {
    condition     = contains(["standard", "premium", "enterprise"], lower(var.pricing_tier))
    error_message = "pricing_tier must be one of: standard, premium, enterprise."
  }
}

########################################
# Unity Catalog
########################################

variable "metastore_name" {
  description = "Name of the Unity Catalog metastore."
  type        = string
  default     = "ub-prod-metastore"
}

variable "metastore_region" {
  description = "Region of the Unity Catalog metastore (e.g., us-east-1)."
  type        = string
  default     = "us-east-1"
}

variable "uc_external_bucket" {
  description = "S3 bucket for UC external locations (managed/external tables)."
  type        = string
  default     = "my-company-dbx-uc-prod"
}

variable "uc_external_prefix" {
  description = "Optional prefix within the UC external bucket."
  type        = string
  default     = "ext"
}

variable "uc_storage_role_arn" {
  description = "IAM role ARN used for Unity Catalog storage credentials."
  type        = string
  default     = "arn:aws:iam::123456789012:role/dbx-uc-storage"
  validation {
    condition     = can(regex("^arn:aws:iam::\\d{12}:role/.+", var.uc_storage_role_arn))
    error_message = "uc_storage_role_arn must be a valid IAM role ARN, e.g., arn:aws:iam::<acct>:role/<name>."
  }
}

########################################
# Cluster (example shared cluster parameters)
########################################

variable "cluster_name" {
  description = "Name of the shared cluster to create (example)."
  type        = string
  default     = "ub-shared-prod"
}

variable "spark_version" {
  description = "Databricks runtime version (e.g., 13.3.x-scala2.12)."
  type        = string
  default     = "13.3.x-scala2.12"
}

variable "node_type_id" {
  description = "Worker node instance type (e.g., i3.xlarge)."
  type        = string
  default     = "i3.xlarge"
}

variable "num_workers" {
  description = "Number of workers for the shared cluster."
  type        = number
  default     = 2
  validation {
    condition     = var.num_workers >= 1
    error_message = "num_workers must be >= 1."
  }
}

########################################
# Pass-2 only (single-pass if provided)
########################################

variable "workspace_url" {
  description = "If provided, enables single-pass by authenticating directly to the workspace."
  type        = string
  default     = ""
}

variable "workspace_pat" {
  description = "Personal Access Token for the workspace (single-pass)."
  type        = string
  default     = ""
  sensitive   = true
}

