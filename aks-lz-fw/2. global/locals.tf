locals {
  # Common tags for all resources
  tags = merge(var.tags, {
    devops           = "github.com/knomdivad/Client-Samples/aks-lz-fw"
    cost_center      = "company"
    operations_team  = "dl-cloud-ops@ccompany.com"
    environment      = var.environment
  })

  region            = terraform.workspace == "central" ? 0 : 1
  location          = terraform.workspace == "central" ? "centralus" : "eastus"
  short_location    = terraform.workspace == "central" ? "cus" : "eus"
  mgmt_vnet_address = var.regions[local.region].address_space
  global_rgs        = ["mgmt-conn", "mgmt", "mon"]
}