locals {
  region      = "us-west-2"
  environment = "prd"
  state_prefix = "abc/larger-upper/${local.environment}"
  #remote_state_path = "s3://${local.bucket}/${local.state_prefix}/${path_relative_to_include()}/terraform.tfstate"
  

  # Role ARNs
  management_role_arn = "arn:aws:iam::000000000000:role/AWSControlTowerExecution"
  datalake_role_arn   = "arn:aws:iam::111111111111:role/AWSControlTowerExecution"
  audit_role_arn      = "arn:aws:iam::222222222222:role/AWSControlTowerAudit"

  tags = {
    Environment  = local.environment
    Project      = "ABC"
    Owner        = "PlatformTeam"
    ManagedBy    = "Terraform"
    BusinessUnit = "DataPlatform"
  }
}

# -------------------------------------------------------------------
# Remote state - stored in management account (via assumed role)
# -------------------------------------------------------------------
# Terraform S3 backend cannot directly assume a role. The credentials you use to run terragrunt must already have access to the bucket (management account).
remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }

  config = {
    bucket         = "terraform-state202506.8258"
    key            = "${local.state_prefix}/${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    encrypt        = true

    # Optionally specify DynamoDB table (also in mgmt account)
    # dynamodb_table = "terraform-locks"
  }
}



# -------------------------------------------------------------------
# Provider - deploys to child account (via assumed role)
# -------------------------------------------------------------------
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# Default provider - Assume into datalake account for resource creation
provider "aws" {
  region = "${local.region}"

  assume_role {
    role_arn     = "${local.datalake_role_arn}"
    session_name = "terraform-datalake-session"
  }

  default_tags {
    tags = ${jsonencode(local.tags)}
  }
}


# Secondary AWS provider alias for Audit account
provider "aws" {
  alias  = "audit"
  region = "us-east-1"

  assume_role {
    role_arn     = "${local.audit_role_arn}"
    session_name = "terraform-audit-session"
  }

  default_tags {
    tags = {
      ManagedBy   = "Terraform"
      Environment = "${local.environment}"
      Project     = "ABC"
    }
  }
}

# Optional: provider for us-east-1 (e.g., global services like CloudFront, ACM)
provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"

  assume_role {
    role_arn     = "${local.datalake_role_arn}"
    session_name = "terraform-datalake-useast1-session"
  }

  default_tags {
    tags = ${jsonencode(local.tags)}
  }
}
EOF
}

# -------------------------------------------------------------------
# Inputs for child modules
# -------------------------------------------------------------------
inputs = {
  region      = local.region
  environment = local.environment
  datalake_role_arn = local.datalake_role_arn
  #remote_state_path = local.remote_state_path
}