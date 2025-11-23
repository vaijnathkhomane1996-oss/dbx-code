# Production Environment Deployment Example

This guide shows how to deploy the Production environment.

## Prerequisites

1. AWS credentials configured (AWS CLI or environment variables)
2. Databricks Account Console access
3. Pre-created MWS objects (credentials, storage config, network, private access settings)
4. Pre-created VPC, subnets, and security groups

## Setup Steps

### 1. Copy the example tfvars file

```bash
cd terraform/prod
cp ../../examples/prod/terraform.tfvars.example terraform.tfvars
```

Or from the repository root:

```bash
cp examples/prod/terraform.tfvars.example terraform/prod/terraform.tfvars
```

### 2. Update terraform.tfvars with your values

Edit `terraform.tfvars` and update:
- `vpc_id` - Your VPC ID
- `private_subnet_ids` - Your private subnet IDs
- `security_group_ids` - Your security group IDs
- `root_bucket_name` - Your desired root bucket name
- `logs_bucket_name` - Your desired logs bucket name
- `databricks_account_id` - Your Databricks account ID
- `databricks_username` - Your Databricks account username
- `databricks_password` - Your Databricks account password
- MWS object IDs (credentials_id, storage_configuration_id, network_id, private_access_settings_id)
- Unity Catalog configuration
- Cluster configuration

### 3. Set sensitive variables (recommended for production)

For production, use environment variables instead of storing passwords in files:

```bash
export TF_VAR_databricks_password="your-secure-password"
export TF_VAR_workspace_pat="your-secure-pat"  # For pass-2
```

Or use a secrets manager integration.

### 4. Pass-1: Initialize and deploy workspace

```bash
# Initialize Terraform
terraform init

# Review the plan (always review in production!)
terraform plan -out=tfplan

# Review the plan file
terraform show tfplan

# Apply (creates S3 bucket and workspace)
terraform apply tfplan
```

After Pass-1 completes, note the `workspace_url` from the outputs.

### 5. Pass-2: Create Unity Catalog and cluster

1. Get a Personal Access Token (PAT) from the workspace UI
2. Update `terraform.tfvars`:
   - Set `workspace_url` to the URL from Pass-1 output
   - Set `workspace_pat` to your PAT (or use TF_VAR_workspace_pat)
3. Uncomment the workspace provider in `provider.tf`
4. Uncomment the workspace provider in `main.tf` providers block

```bash
# Review pass-2 changes
terraform plan -out=tfplan-pass2
terraform show tfplan-pass2

# Apply pass-2 changes
terraform apply tfplan-pass2
```

## Example Commands with tfvars

```bash
# Using terraform.tfvars (default)
terraform init
terraform plan -out=tfplan
terraform apply tfplan

# Or specify the file explicitly
terraform plan -var-file=terraform.tfvars -out=tfplan
terraform apply tfplan
```

## Outputs

After deployment, view outputs:

```bash
terraform output
```

Key outputs:
- `workspace_url` - Databricks workspace URL
- `workspace_id` - Databricks workspace ID
- `metastore_id` - Unity Catalog metastore ID (after pass-2)
- `dbx_bucket_name` - S3 bucket name created for Databricks
- `dbx_bucket_arn` - S3 bucket ARN

## Production Best Practices

1. **Always use plan files**: Save plans and review before applying
2. **Use version control**: Commit terraform code, not tfvars with secrets
3. **Use secrets management**: Store passwords/PATs in AWS Secrets Manager or similar
4. **Review changes**: Always review plans before applying in production
5. **Backup state**: Ensure state file backups are configured
6. **Use locking**: Ensure DynamoDB table is configured for state locking

## Troubleshooting

- Ensure backend S3 bucket exists before `terraform init`
- Verify VPC and subnet IDs are correct
- Check that MWS object IDs exist in your Databricks account
- For pass-2, ensure workspace is accessible and PAT is valid
- Verify IAM permissions for state bucket access

