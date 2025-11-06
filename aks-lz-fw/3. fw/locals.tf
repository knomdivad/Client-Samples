locals {
  enviornment     = "prd"
  vms             = ["01", "02"]
  nics            = ["mgmt", "out", "in"]
  allnics         = setproduct(local.vms, local.nics)
  location        = terraform.workspace == "central" ? "centralus" : "eastus"
  short_location  = terraform.workspace == "central" ? "cnc" : "cne"
  publisher       = "cisco"
  plan            = "asav-azure-payg"
  offer           = "cisco-asav"
  version         = "920210.0.0"
  sku             = "asav-azure-payg"
  cbnms_addresses = ["10.24.0.0/24", "10.24.1.0/24"]

  tags = {
    cost_center      = "company"
    enviornment      = "prd"
    operations_team  = "dl-cloud-ops@company.com"
  }
}
