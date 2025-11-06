###############################################################
# Private endpoints
###############################################################

data "azurerm_private_dns_zone" "pe_blob" {
  provider = azurerm.vwan
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-alz-cus-pvtlink"
}

data "azurerm_private_dns_zone" "pe_acr" {
  provider = azurerm.vwan
  name                = "privatelink.azurecr.io"
  resource_group_name = "rg-alz-cus-pvtlink"
}

data "azurerm_private_dns_zone" "pe_kv" {
  provider = azurerm.vwan
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = "rg-alz-cus-pvtlink"
}