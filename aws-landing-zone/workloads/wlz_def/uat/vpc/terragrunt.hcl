
include "root" {
  path = "${get_terragrunt_dir()}/../root.hcl"
}

#dependency "tgw" {
  #config_path = "../tgw"
 # mock_outputs = {
 #  transit_gateway_id = "tgw-0000"
  #}
#}

terraform {
  source = "../../../modules/vpc"
}

inputs = {
  region      = "us-west-2"
 
  environment      = "uat" #customer to modify
  account_name     = "upper-uat" #customer to modify
  application_name = "DEF" #customer to modify
  cost_center      = "1234" #customer to modify
  business_unit    = "company-def" #customer to modify
  # VPC CIDR
  vpc_cidr = "10.131.14.0/23"

  # AZs for high availability
  azs = ["us-west-2a", "us-west-2b", "us-west-2c"]

  # Subnets (per your layout)
compute_cidrs   = ["10.131.14.0/27", "10.131.14.32/27", "10.131.14.64/27"]
data_cidrs      = ["10.131.14.96/27", "10.131.14.128/27", "10.131.14.160/27"]
endpoints_cidrs = ["10.131.14.192/27", "10.131.14.224/27", "10.131.15.0/27"]
public_cidrs    = ["10.131.15.32/27", "10.131.15.64/27", "10.131.15.96/27"]
reserved_cidr   = "10.131.15.128/27"

  # Disable direct internet for data tier
  allow_data_internet = false

# TGW routing  (uncomment if using TGW)
  #enable_tgw_routing  = true
  #transit_gateway_id  = dependency.tgw.outputs.transit_gateway_id
  #hub_cidr            = "10.100.0.0/16" # Give your TGW hub CIDR for routing tables


  base_tags = {}
  additional_tags = {
   ManagedBy = "Terraform"
  }
}
