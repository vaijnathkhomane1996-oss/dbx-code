# Databricks Platform Example (INTG Environment)

This directory contains an end-to-end Terraform example that uses the **root Databricks platform module** (Repo 1) to deploy the **INTG Databricks environment** on AWS.

This example provisions:

- **One Databricks Workspace** (via MWS APIs)
- **One Unity Catalog Metastore**, Storage Credential, and External Location
- **Multiple Interactive Clusters** inside the same workspace
- **One shared S3 bucket** for logs, artifacts, and UC storage
- Uses the **existing VPC** (no networking created)
- Applies **Urbint mandatory tagging** and naming conventions across all resources

---

## What This Example Deploys

This example configures a complete Databricks data plane using best practices:

### ✔ Workspace (MWS API)
Creates a Databricks workspace using:
- Databricks **Account ID**
- MWS **Credentials**
- **Storage Configuration**
- **Network configuration**
- **Private Access Settings**

Workspace networking is attached to your **existing VPC** using:
- `vpc_id`
- `private_subnet_ids`
- `security_group_ids`

### ✔ Unity Catalog (single metastore)
Provisioned for the workspace and includes:
- UC Metastore
- Storage Credential
- External Location
- All linked to the shared S3 bucket

### ✔ Multiple Clusters
Defines one or more clusters using:

```hcl
workspace.clusters = {
  cl1 = { ... }
  cl2 = { ... }
  cl3 = { ... }
}


### ✔ Unity Catalog (single metastore)
Provisioned for the workspace and includes:
- One **Unity Catalog Metastore**
- **Storage Credential**
- **External Location**
- Linked to the same shared S3 bucket

---

### ✔ Multiple Catalogs (NEW)
This example now supports creating **multiple catalogs inside a single metastore** using:

```hcl
workspace.catalogs = {
  catalog1 = { name = "dp_intg_prod",      comment = "Production data" }
  catalog2 = { name = "dp_intg_analytics", comment = "Analytics dataset" }
  catalog3 = { name = "dp_intg_bronze",    comment = "Raw landing zone" }
}