# ub-tf-dbx-platform (Root Module)

## Overview

This Terraform module deploys a **complete Databricks platform stack on AWS**, including:

- **One Databricks Workspace** (via MWS / Accounts APIs)
- **One Unity Catalog Metastore**, Storage Credential, and External Location
- **Multiple Databricks Clusters** inside the same workspace
- A **shared S3 bucket** for logs, artifacts, and UC storage
- Mandatory **Urbint tagging** and standardized naming conventions

Unlike earlier multi-stack versions, this module is now designed for **a single workspace deployment**, with support for **multiple clusters per workspace**.

This module consumes **an existing VPC**—no networking resources are created here.

---

## Architecture

### What this module creates **once**:
- **Shared S3 bucket** for artifacts/logs and UC storage  
- **Consistent naming** based on product, environment, and region  
- **Mandatory corporate tagging** applied to all resources

### What this module creates **per deployment**:
- **Databricks Workspace**
- **Unity Catalog Metastore**, **Storage Credential**, and **External Location**
- **Multiple Clusters** (defined under `workspace.clusters`)

Example:  
If `workspace.clusters` contains 3 cluster definitions, this module will create:
- 1 Workspace  
- 1 UC Metastore  
- 3 Clusters in the same workspace  

---

## Features

- **Single workspace deployment**
- **Multiple cluster support** using `for_each`
- **Unity Catalog provisioning**
- **Shared S3 bucket** created via `ub-tf-aws-s3` submodule
- **Strict mandatory tag validation**
- **Consistent naming patterns** across all resources
- **Requires existing VPC** (no VPC components created)

---

## Requirements

- **Terraform >= 1.6.0**
- Providers:
  - AWS >= 5.x
  - Databricks >= 1.51.0

---

## Inputs

### Core Configuration

| Variable       | Description                   | Type   | Required |
|----------------|-------------------------------|--------|----------|
| product_name   | Product slug                  | string | yes |
| service        | Service name (e.g., databricks) | string | yes |
| environment    | Deployment environment        | string | yes |
| region         | AWS region                    | string | yes |

---

### Existing VPC Inputs

| Variable            | Description                                   | Type          | Required |
|---------------------|-----------------------------------------------|---------------|----------|
| vpc_id              | Existing VPC ID                               | string        | yes |
| private_subnet_ids  | Private subnets used for workspace compute    | list(string)  | yes |
| security_group_ids  | Security groups for workspace & clusters      | list(string)  | yes |

---

### Databricks Account / MWS Inputs

| Variable                           | Description                          | Type   | Required |
|------------------------------------|--------------------------------------|--------|----------|
| databricks_account_id              | Databricks Account ID                | string | yes |
| mws_credentials_id                 | MWS Credentials object ID            | string | yes |
| mws_storage_config_id              | MWS Storage Configuration object ID  | string | yes |
| mws_network_id                     | MWS Network object ID                | string | yes |
| mws_private_access_settings_id     | MWS Private Access Settings object ID | string | yes |

---

### Workspace Configuration (single workspace)

`var.workspace` defines the workspace, UC metastore, and clusters:

```hcl
workspace = {
  workspace_name = string
  pricing_tier   = string

  # Unity Catalog
  uc_metastore_name   = string
  uc_metastore_region = string
  uc_external_prefix  = string
  uc_storage_role_arn = string

  # Multiple clusters
  clusters = {
    <cluster_key> = {
      cluster_name  = string
      spark_version = string
      node_type_id  = string
      num_workers   = number
    }
  }
}
