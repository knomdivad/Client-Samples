# ###############################################################
# # VWAN Hub References - West US
# ###############################################################
# # Secure Spoke Resource Group
# data "azurerm_resource_group" "secure-spoke-wus" {
#   provider = azurerm.vwan
#   name     = "prd-alz-scrspk-wus-rg"
# }

# # Secure Spoke VNet
# data "azurerm_virtual_network" "secure-spoke-wus" {
#   provider = azurerm.vwan
#   name                = "prd-alz-scrspk-wus-vnet"
#   resource_group_name = "prd-alz-scrspk-wus-rg"
# }

# data "azurerm_virtual_hub_connection" "vhub-conn-wus" {
#   provider = azurerm.vwan
#   name                = "prd-alz-scrspk-to-vwan-wus"
#   virtual_hub_name    = "prd-alz-vhub-wus"
#   resource_group_name = "prd-alz-vwan-wus-rg"
# }

# # VWan VNet
# data "azurerm_virtual_network" "vwan-wus" {
#   provider = azurerm.vwan
#   name                = "prd-alz-vwan-vnet-wus"
#   resource_group_name = "prd-alz-vwan-wus-rg"
# }

# # VWan Resource Group
# data "azurerm_resource_group" "vwan-wus-rg" {
#   provider = azurerm.vwan
#   name     = "prd-alz-vwan-wus-rg"
# }

# # Virtual Hub
# data "azurerm_virtual_hub" "vhub-wus" {
#   provider = azurerm.vwan
#   name                = "prd-alz-vhub-wus"
#   resource_group_name = data.azurerm_resource_group.vwan-wus-rg.name
# }