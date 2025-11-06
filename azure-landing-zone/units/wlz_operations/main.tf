###############################################################
# VWAN Hub References
###############################################################

data "azurerm_virtual_network" "vwan-vnet" {
  provider            = azurerm.vwan
  name                = "vnet-alz-conn-eus"
  resource_group_name = "rg-alz-conn-eus"
}

data "azurerm_resource_group" "vwan-rg" {
  provider = azurerm.vwan
  name     = "rg-alz-conn-eus"
}

data "azurerm_virtual_hub" "vwan-vhub" {
  provider            = azurerm.vwan
  name                = "vhub-alz-conn-eus"
  resource_group_name = data.azurerm_resource_group.vwan-rg.name
}

data "azurerm_private_dns_zone" "pe_blob" {
  provider = azurerm.vwan
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-alz-pvtlink-eus"
}

data "azurerm_private_dns_zone" "pe_acr" {
  provider = azurerm.vwan
  name                = "privatelink.azurecr.io"
  resource_group_name = "rg-alz-pvtlink-eus"
}