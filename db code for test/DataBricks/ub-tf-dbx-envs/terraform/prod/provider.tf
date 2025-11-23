provider "aws" {
  region = var.region
}

# Always enabled (Pass-1 and Pass-2)
provider "databricks" {
  alias      = "mws"
  host       = "https://accounts.cloud.databricks.com"
  account_id = var.databricks_account_id
  username   = var.databricks_username
  password   = var.databricks_password
}

# PASS-2 ONLY: uncomment after Pass-1
# provider "databricks" {
#   alias = "workspace"
#   host  = var.workspace_url
#   token = var.workspace_pat
# }

