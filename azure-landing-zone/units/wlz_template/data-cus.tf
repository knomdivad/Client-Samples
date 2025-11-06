# ###############################################################
# # VWAN Hub References - East US
# ###############################################################
# # Secure Spoke Resource Group
# data "azurerm_resource_group" "secure-spoke-cus" {
#   provider = azurerm.vwan
#   name     = "prd-alz-scrspk-cus-rg"
# }

# # Secure Spoke VNet
# data "azurerm_virtual_network" "secure-spoke-cus" {
#   provider = azurerm.vwan
#   name                = "alz-scrspk-prd-alz-scrspk-cus-vnet"
#   resource_group_name = "prd-alz-scrspk-cus-rg"
# }

# data "azurerm_virtual_hub_connection" "vhub-conn-cus" {
#   provider = azurerm.vwan
#   name                = "prd-alz-scrspk-to-vwan-cus"
#   virtual_hub_name    = "prd-alz-vhub-cus"
#   resource_group_name = "prd-alz-vwan-cus-rg"
# }

# # VWan VNet
# data "azurerm_virtual_network" "vwan-cus" {
#   provider = azurerm.vwan
#   name                = "prd-alz-vwan-vnet-cus"
#   resource_group_name = "prd-alz-vwan-cus-rg"
# }

# VWan Resource Group
data "azurerm_resource_group" "vwan-cus-rg" {
  provider = azurerm.vwan
  name     = "rg-alz-cus-vwan"
}

# Virtual Hub
data "azurerm_virtual_hub" "vhub-cus" {
  provider = azurerm.vwan
  name                = "prd-alz-vhub-cus"
  resource_group_name = data.azurerm_resource_group.vwan-cus-rg.name
}