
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
 
  environment      = "dev" #customer to modify
  account_name     = "lower-dev" #customer to modify
  application_name = "ABC" #customer to modify
  cost_center      = "1234" #customer to modify
  business_unit    = "DataPlatform" #customer to modify
  # VPC CIDR
  vpc_cidr = "10.131.6.0/23"

  # AZs for high availability
  azs = ["us-west-2a", "us-west-2b"]

  # Subnets (per your layout)
  compute_cidrs   = ["10.131.6.0/26", "10.131.6.64/26"]
  data_cidrs      = ["10.131.6.128/26", "10.131.6.192/26"]
  endpoints_cidrs = ["10.131.7.0/27", "10.131.7.32/27"]
  nat_cidrs       = ["10.131.7.64/27", "10.131.7.96/27"]
  reserved_cidr   = "10.131.7.128/25"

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
