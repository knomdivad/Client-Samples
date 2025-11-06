include "root" {
  path = "${get_terragrunt_dir()}/../root.hcl"
}

terraform {
   source = "../../../modules/account_baselines"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    vpc_id = "vpc-12345678"
    tags   = {
      Environment = "prd"
      Project     = "ABC"
    }
  }
}

inputs = {
region           = "us-west-2"
  environment      = "prd" #customer to modify
  account_name     = "prd-account" #customer to modify
  application_name = "ABC" #customer to modify
  cost_center      = "1234" #customer to modify
  business_unit    = "DataPlatform" #customer to modify
  account_id      = "111111111111"  # replace with your account ID


  # CloudTrail setup (empty means it creates its own bucket)
  cloudtrail_bucket = ""

 #base_tags = dependency.vpc.outputs.tags

  additional_tags = {
    ManagedBy = "Terraform"
  }
}
