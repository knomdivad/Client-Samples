# Shared Variables for All ALZ# Fetch remote state from the shared module
locals {
  tags = {
    "Application" : "ALZ Secure Spoke",
    "BuildBy" : "Company",
    "BuildDate" : "20250509",
    "BusinessUnit" : "InfraOps",
    "Compliance" : "None",
    "CostCenter" : "None",
    "Environment" : "prd",
    "ManagedBy" : "Terraform",
    "Project" : "None",
    "ServiceLevel" : "None"
  }
  app_name           = "alz-scrspk-"
  st_app_name        = "dgsalzscrspk"
  env_name           = "prd"
  location           = "eastus"
  location_shortname = "eus"

  vnet_cidr    = "10.26.0.0/23"
  panorama_ip  = "1.2.3.4" # TODO: whitelist public IP addresses that will be used to manage the appliances
  fw_image_sku = "byol"
}
