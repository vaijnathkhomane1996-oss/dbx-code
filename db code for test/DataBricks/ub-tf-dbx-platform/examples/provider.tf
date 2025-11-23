provider "aws" {
  region = var.region
}

# Workspace-level Databricks provider (for data plane usage, if needed)
# Root module itself uses MWS API via account & MWS IDs.
provider "databricks" {
  host  = var.databricks_host
  token = var.databricks_token
}
