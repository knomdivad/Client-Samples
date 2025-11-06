include "root" {
  path = "${get_terragrunt_dir()}/../root.hcl"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    vpc_id = "vpc-12345678"
    tags   = {
      Environment = "dev"
      Project     = "DEF"
    }
  }
}




terraform {
  source = "../../../modules/security"
}

inputs = {
  region           = "us-west-2"
  environment      = "dev" #customer to modify
  account_name     = "lower-dev" #customer to modify
  application_name = "DEF" #customer to modify
  cost_center      = "1234" #customer to modify
  business_unit    = "DataPlatform" #customer to modify


  # VPC ID from the vpc module outputs
  vpc_id = dependency.vpc.outputs.vpc_id

  # default CIDRs - tweak to appropriate allowed ranges
  databricks_allowed_cidrs = ["0.0.0.0/0"]
  glue_allowed_cidrs       = ["0.0.0.0/0"]

  base_tags = dependency.vpc.outputs.tags

  additional_tags = {
    ManagedBy = "Terraform"
  }
}
