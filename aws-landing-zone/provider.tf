terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"

    }
  }
  backend "s3" {
    # Cannot use variables here
    bucket = "terraform-state202506.8258" # aws_s3_bucket.state.id
    key    = "terraform.tfstate"
    region = "us-west-2"
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "audit"
  region = var.region
  assume_role {
    role_arn = "arn:aws:iam::${var.accounts.audit}:role/AWSControlTowerExecution"
  }

  default_tags {
    tags = {
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "tgw-us-east-1"
  region = "us-east-1"

  assume_role {
    role_arn = "arn:aws:iam::${module.tgw_account.account_id}:role/AWSControlTowerExecution"
  }

  default_tags {
    tags = {
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "tgw-us-west-2"
  region = "us-west-2"

  assume_role {
    role_arn = "arn:aws:iam::${module.tgw_account.account_id}:role/AWSControlTowerExecution"
  }

  default_tags {
    tags = {
      ManagedBy = "Terraform"
    }
  }
}
