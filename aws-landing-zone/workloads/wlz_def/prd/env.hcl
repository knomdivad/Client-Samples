locals {
  region          = "us-west-2"
  environment     = "prd"
  account_name    = "upper-prd"
  application_name = "DEF"
  cost_center     = "1234"
  business_unit   = "company-def"
  azs             = ["us-west-2a", "us-west-2b", "us-west-2c"]

  # Environment-specific CIDRs
  vpc_cidr        = "10.131.12.0/23"
  compute_cidrs   = ["10.131.12.0/27", "10.131.12.32/27", "10.131.12.64/27"]
  data_cidrs      = ["10.131.12.96/27", "10.131.12.128/27", "10.131.12.160/27"]
  endpoints_cidrs = ["10.131.12.192/27", "10.131.12.224/27", "10.131.13.0/27"]
  nat_cidrs       = ["10.131.13.32/27", "10.131.13.64/27", "10.131.13.96/27"]
  reserved_cidr   = "10.131.13.128/27"
}
