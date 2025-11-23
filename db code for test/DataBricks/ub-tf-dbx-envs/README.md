================================================================================
IMPORTANT STEPS FOR DATABRICKS DEPLOYMENT - PASS-1 and PASS-2
================================================================================

================================================================================
PASS-1 (Create S3 + Databricks Workspace)
================================================================================

STEP 1: Prepare Variables File
-------------------------------

OPTION A - MANUAL (Using Text Editor):
1. Copy example tfvars file:
   - Integration: Open examples/intg/terraform.tfvars.example
   - Staging:     Open examples/stag/terraform.tfvars.example
   - Production:  Open examples/prod/terraform.tfvars.example
2. Create new file in terraform/<env>/ directory named terraform.tfvars
3. Copy all content from example file to terraform.tfvars
4. Edit terraform.tfvars manually with your actual values:
   - vpc_id, private_subnet_ids, security_group_ids
   - root_bucket_name, logs_bucket_name
   - databricks_account_id, databricks_username, databricks_password
   - credentials_id, storage_configuration_id, network_id, private_access_settings_id
   - metastore/cluster values (can keep defaults if desired)
5. Save the file

OPTION B - COMMAND LINE:
1. Copy example tfvars to environment folder:
   Integration:  cp examples/intg/terraform.tfvars.example terraform/intg/terraform.tfvars
   Staging:      cp examples/stag/terraform.tfvars.example terraform/stag/terraform.tfvars
   Production:  cp examples/prod/terraform.tfvars.example terraform/prod/terraform.tfvars

2. Edit terraform.tfvars using your preferred editor:
   vi terraform/<env>/terraform.tfvars
   OR
   nano terraform/<env>/terraform.tfvars
   OR
   code terraform/<env>/terraform.tfvars  (VS Code)

3. Update values as needed (same values as Manual option above)

OPTION C - COMMAND LINE (Using sed/awk for batch updates):
# Example: Update workspace name
sed -i '' 's/vpc-0123456789abcdef0/YOUR_VPC_ID/g' terraform/<env>/terraform.tfvars

STEP 2: Update Backend Configuration
--------------------------------------

OPTION A - MANUAL (Using Text Editor):
1. Open terraform/<env>/backend.tf
2. Update the following values:
   - bucket: "your-s3-bucket-name"
   - key: "dbx-envs/<env>/terraform.tfstate" (keep env-specific)
   - region: "your-aws-region" (e.g., "us-east-1")
   - dynamodb_table: "your-dynamodb-table-name" (optional)
3. Save the file

OPTION B - COMMAND LINE:
# Using sed to update backend.tf
sed -i '' 's/urbint-terraform-state/YOUR_BUCKET_NAME/g' terraform/<env>/backend.tf
sed -i '' 's/us-east-1/YOUR_REGION/g' terraform/<env>/backend.tf

STEP 3: Set Sensitive Variables (Optional but Recommended)
------------------------------------------------------------

OPTION A - MANUAL (Using Environment Variables):
# Set in your shell session or ~/.bashrc/~/.zshrc
export TF_VAR_databricks_password="your-account-password"

OPTION B - COMMAND LINE (One-time export):
export TF_VAR_databricks_password="your-account-password"

# To persist across sessions, add to ~/.zshrc or ~/.bashrc:
echo 'export TF_VAR_databricks_password="your-account-password"' >> ~/.zshrc

STEP 4: Deploy (Works the Same for Both Manual and Command Line)
-----------------------------------------------------------------

cd terraform/<env>
terraform init
terraform plan    # Review the plan before applying
terraform apply   # Type 'yes' when prompted, or use: terraform apply -auto-approve

STEP 5: Capture Outputs
-----------------------

OPTION A - MANUAL:
1. Run: terraform output
2. Copy the workspace_url value from the output
3. Save it for Pass-2

OPTION B - COMMAND LINE:
# Save workspace_url to a variable
WORKSPACE_URL=$(terraform output -raw workspace_url)
echo "Workspace URL: $WORKSPACE_URL"
echo $WORKSPACE_URL > workspace_url.txt

# Or export for use in next steps
export WORKSPACE_URL=$(terraform output -raw workspace_url)


================================================================================
PASS-2 (Create Unity Catalog + Cluster)
================================================================================

STEP 1: Get Personal Access Token (PAT)
---------------------------------------
- Log into the Databricks workspace (use workspace_url from Pass-1)
- Go to User Settings > Access Tokens
- Generate a new token
- Copy the token (you won't see it again!)

STEP 2: Update Variables for Pass-2
------------------------------------

OPTION A - MANUAL (Using Text Editor):
1. Open terraform/<env>/terraform.tfvars
2. Update the following:
   - workspace_url = "https://xxxx.cloud.databricks.com" (from Pass-1 output)
   - workspace_pat = "dapi1234..." (your PAT token)
3. Save the file

OPTION B - COMMAND LINE:
# Update workspace_url (assuming you saved it earlier)
sed -i '' 's|workspace_url = ""|workspace_url = "'$WORKSPACE_URL'"|g' terraform/<env>/terraform.tfvars

# Or set via environment variable instead
export TF_VAR_workspace_url="https://xxxx.cloud.databricks.com"
export TF_VAR_workspace_pat="dapi1234..."

# If using environment variables, you can leave tfvars with empty strings

OPTION C - COMMAND LINE (Interactive):
# Read workspace URL from file or previous output
read -p "Enter workspace URL: " WS_URL
sed -i '' "s|workspace_url = \"\"|workspace_url = \"$WS_URL\"|g" terraform/<env>/terraform.tfvars

read -p "Enter workspace PAT: " WS_PAT
sed -i '' "s|workspace_pat = \"\"|workspace_pat = \"$WS_PAT\"|g" terraform/<env>/terraform.tfvars

STEP 3: Enable Workspace Provider
---------------------------------

OPTION A - MANUAL (Using Text Editor):
1. Open terraform/<env>/provider.tf
2. Find the commented workspace provider block:
   # provider "databricks" {
   #   alias = "workspace"
   #   host  = var.workspace_url
   #   token = var.workspace_pat
   # }
3. Uncomment it (remove # symbols):
   provider "databricks" {
     alias = "workspace"
     host  = var.workspace_url
     token = var.workspace_pat
   }
4. Save the file

5. Open terraform/<env>/main.tf
6. Find the providers block in the module:
   providers = {
     aws            = aws
     databricks.mws = databricks.mws
     # PASS-2 ONLY: add this line after uncommenting workspace provider in providers.tf
     # databricks.workspace = databricks.workspace
   }
7. Uncomment the databricks.workspace line:
   providers = {
     aws            = aws
     databricks.mws = databricks.mws
     databricks.workspace = databricks.workspace
   }
8. Save the file

OPTION B - COMMAND LINE (Using sed):
# Uncomment workspace provider in provider.tf
sed -i '' 's/^# provider "databricks" {/provider "databricks" {/g' terraform/<env>/provider.tf
sed -i '' 's/^#   alias = "workspace"/  alias = "workspace"/g' terraform/<env>/provider.tf
sed -i '' 's/^#   host  = var.workspace_url/  host  = var.workspace_url/g' terraform/<env>/provider.tf
sed -i '' 's/^#   token = var.workspace_pat/  token = var.workspace_pat/g' terraform/<env>/provider.tf
sed -i '' 's/^# }/}/g' terraform/<env>/provider.tf

# Uncomment workspace provider in main.tf
sed -i '' 's|^    # databricks.workspace = databricks.workspace|    databricks.workspace = databricks.workspace|g' terraform/<env>/main.tf

OPTION C - COMMAND LINE (Using awk for multiline):
# More sophisticated approach for provider.tf
awk '/^# provider "databricks" {/,/^# }/ {
    if (/^# provider "databricks" {/) gsub(/^# /, "")
    if (/^#   alias/) gsub(/^# /, "")
    if (/^#   host/) gsub(/^# /, "")
    if (/^#   token/) gsub(/^# /, "")
    if (/^# }/) gsub(/^# /, "")
}1' terraform/<env>/provider.tf > terraform/<env>/provider.tf.tmp && mv terraform/<env>/provider.tf.tmp terraform/<env>/provider.tf

STEP 4: Deploy Pass-2 (Works the Same for Both Manual and Command Line)
-------------------------------------------------------------------------

cd terraform/<env>
terraform plan    # Review changes before applying
terraform apply   # Type 'yes' when prompted, or use: terraform apply -auto-approve

STEP 5: Verify Outputs
----------------------

# Check all outputs
terraform output

# Verify metastore was created (should not be null now)
terraform output metastore_id


================================================================================
QUICK REFERENCE COMMANDS
================================================================================

# Complete Pass-1 workflow (replace <env> with intg/stag/prod):
cp examples/<env>/terraform.tfvars.example terraform/<env>/terraform.tfvars
# Edit terraform/<env>/terraform.tfvars with your values
cd terraform/<env>
terraform init
terraform plan
terraform apply
terraform output workspace_url  # Save this for Pass-2

# Complete Pass-2 workflow:
# 1. Get PAT from workspace UI
# 2. Update workspace_url and workspace_pat in terraform.tfvars
# 3. Uncomment provider blocks (manual or using sed commands above)
cd terraform/<env>
terraform plan
terraform apply
terraform output  # Verify all outputs

# Set sensitive variables via environment (recommended):
export TF_VAR_databricks_password="your-password"
export TF_VAR_workspace_pat="your-pat"
export TF_VAR_workspace_url="your-workspace-url"

# View outputs in different formats:
terraform output                    # Human readable
terraform output -json              # JSON format
terraform output -raw workspace_url # Raw value only


================================================================================
NOTES & BEST PRACTICES
================================================================================

1. Keep terraform/<env>/terraform.tfvars out of git (already git-ignored)
2. Use separate S3 state keys per environment in backend.tf
3. Always review terraform plan before applying, especially in production
4. Use environment variables for sensitive values instead of storing in files
5. Keep workspace_url and PAT secure - they provide full access to your workspace
6. After Pass-1, verify workspace is accessible before proceeding to Pass-2
7. Test in integration/staging before deploying to production
8. Back up state files regularly (if not using S3 versioning)


# ub-tf-data-platform-envs

Environment deployment repository for Databricks on AWS using:
- Repo B (product module) which composes:
  - Repo A (workspace, unity-catalog, cluster submodules)
  - Your prebuilt S3 module (single bucket)

## Repository Structure

```
ub-tf-data-platform-envs/
├── README.md                    # Environment repository documentation
├── .gitignore                   # Git ignore rules
├── terraform/                   # All Terraform code
│   ├── intg/                    # Integration environment
│   │   ├── main.tf              # Infrastructure module call
│   │   ├── variables.tf         # Environment-specific variables
│   │   ├── outputs.tf           # Environment outputs
│   │   ├── backend.tf           # State management
│   │   ├── provider.tf          # Provider configuration
│   │   └── versions.tf           # Terraform and provider versions
│   ├── stag/                    # Staging environment
│   │   ├── main.tf              # Infrastructure module call
│   │   ├── variables.tf         # Environment-specific variables
│   │   ├── outputs.tf           # Environment outputs
│   │   ├── backend.tf           # State management
│   │   ├── provider.tf          # Provider configuration
│   │   └── versions.tf          # Terraform and provider versions
│   └── prod/                    # Production environment
│       ├── main.tf              # Infrastructure module call
│       ├── variables.tf         # Environment-specific variables
│       ├── outputs.tf           # Environment outputs
│       ├── backend.tf           # State management
│       ├── provider.tf          # Provider configuration
│       └── versions.tf          # Terraform and provider versions
└── examples/                    # Example files and deployment guides
    ├── intg/                    # Integration examples
    │   ├── terraform.tfvars.example  # Example variables file template
    │   └── EXAMPLE_DEPLOYMENT.md     # Deployment guide and examples
    ├── stag/                    # Staging examples
    │   ├── terraform.tfvars.example  # Example variables file template
    │   └── EXAMPLE_DEPLOYMENT.md     # Deployment guide and examples
    └── prod/                    # Production examples
        ├── terraform.tfvars.example  # Example variables file template
        └── EXAMPLE_DEPLOYMENT.md     # Deployment guide and examples
```

## Two-Pass Deployment Flow

### Pass-1: Create S3 + Workspace
- Only MWS provider active
- `workspace_url` and `workspace_pat` variables are empty (default to "")

### Pass-2: Create UC + Cluster
- Uncomment workspace provider in `provider.tf`
- Set `workspace_url` (from pass-1 output) and `workspace_pat` (PAT from workspace UI) as variables or in environment-specific configuration
- Add `databricks.workspace = databricks.workspace` to module providers in `main.tf`

## Deployment Commands

### Integration Environment
```bash
cd terraform/intg
terraform init
terraform plan
terraform apply
# After pass-1: set workspace_url & PAT; uncomment provider; add providers map line
terraform apply
```

### Staging Environment
```bash
cd terraform/stag
terraform init
terraform plan
terraform apply
# After pass-1: set workspace_url & PAT; uncomment provider; add providers map line
terraform apply
```

### Production Environment
```bash
cd terraform/prod
terraform init
terraform plan
terraform apply
# After pass-1: set workspace_url & PAT; uncomment provider; add providers map line
terraform apply
```

## Environment Configuration

Each environment directory in `terraform/` contains:
- **variables.tf**: Environment-specific variable definitions with defaults
- **backend.tf**: Terraform state backend configuration (S3 bucket and key are environment-specific)
- **provider.tf**: AWS and Databricks provider configurations
- **main.tf**: Module call to the Databricks infrastructure module
- **outputs.tf**: Environment-specific outputs (workspace URL, ID, metastore ID, bucket details)
- **versions.tf**: Terraform and provider version constraints

Each environment directory in `examples/` contains:
- **terraform.tfvars.example**: Example variables file template with all required variables
- **EXAMPLE_DEPLOYMENT.md**: Step-by-step deployment guide with examples

## Quick Start

### 1. Copy and Configure Variables

For each environment, copy the example tfvars file from the examples folder and customize it:

```bash
cd terraform/intg  # or stag/prod
cp ../../examples/intg/terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your actual values
```

Or from the examples directory:

```bash
cp examples/intg/terraform.tfvars.example terraform/intg/terraform.tfvars
# Edit terraform/intg/terraform.tfvars with your actual values
```

### 2. Deploy

Follow the detailed instructions in `EXAMPLE_DEPLOYMENT.md` for each environment, or use the basic commands below:

```bash
terraform init
terraform plan
terraform apply
```

For detailed examples and step-by-step instructions, see:
- `examples/intg/EXAMPLE_DEPLOYMENT.md` - Integration environment
- `examples/stag/EXAMPLE_DEPLOYMENT.md` - Staging environment  
- `examples/prod/EXAMPLE_DEPLOYMENT.md` - Production environment

## Customization

1. **Update backend configuration**: Edit `terraform/<env>/backend.tf` to set your S3 bucket, region, and state key
2. **Configure variables**: 
   - Use `examples/<env>/terraform.tfvars.example` as a template
   - Copy to `terraform/<env>/terraform.tfvars` (git-ignored) and update with your values
   - Or set defaults in `terraform/<env>/variables.tf`
3. **Update module source**: Edit `terraform/<env>/main.tf` to point to your module repository and version
4. **Set sensitive variables**: Use environment variables (e.g., `TF_VAR_databricks_password`) instead of storing in files

## Notes

- Each environment has its own Terraform state file stored in S3
- Variables have sensible defaults but should be customized per environment
- Sensitive variables (passwords, PATs) should be provided via environment variables or secure variable files
- The workspace provider should only be enabled after Pass-1 completes successfully
