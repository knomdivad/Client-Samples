resource "azurerm_virtual_network" "vnet_hub" {
  address_space       = [local.network_cidr.vnetgw_cidr]
  location            = azurerm_resource_group.rg.location
  name                = local.resource_group_name
  resource_group_name = azurerm_resource_group.rg.name
}

module "avm-ptn-vnetgateway" {
  source  = "Azure/avm-ptn-vnetgateway/azurerm"
  version = "0.6.3"
  providers = {
    azurerm = azurerm.conn
  }

  location              = local.deployment.location
  name                  = local.vnetgw_name
  subnet_address_prefix = local.network_cidr.vwan_hub
  virtual_network_id    = azurerm_virtual_network.vnet_hub.id

  enable_telemetry = false
}