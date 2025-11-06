include "root" {
 path = find_in_parent_folders("root.hcl")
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
  environment      = "prd"
  account_name     = "upper-prd"
  application_name = "DEF"
  cost_center      = "1234"
  business_unit    = "company-def"
  # VPC CIDR
  vpc_cidr = "10.131.12.0/23"

  # AZs for high availability
  azs = ["us-west-2a", "us-west-2b","us-west-2c"]

  # Subnets (per your layout)
compute_cidrs   = ["10.131.12.0/27", "10.131.12.32/27", "10.131.12.64/27"]
data_cidrs      = ["10.131.12.96/27", "10.131.12.128/27", "10.131.12.160/27"]
endpoints_cidrs = ["10.131.12.192/27", "10.131.12.224/27", "10.131.13.0/27"]
nat_cidrs    = ["10.131.13.32/27", "10.131.13.64/27", "10.131.13.96/27"]
reserved_cidr   = "10.131.13.128/27"

  # Disable direct internet for data tier
  allow_data_internet = false

  # TGW routing  (uncomment if using TGW)
  #enable_tgw_routing  = true
  #transit_gateway_id  = dependency.tgw.outputs.transit_gateway_id
  #hub_cidr            = "10.100.0.0/16" # Give your TGW hub CIDR for routing tables

  additional_tags = {
   ManagedBy = "Terraform"
  }
}


