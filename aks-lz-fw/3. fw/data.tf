# Get the hub network resource group
data "azurerm_resource_group" "hub" {
  name = "company-connectivity-${local.location}"
}

# Get the hub vnet
data "azurerm_virtual_network" "hub" {
  name                = "company-hub-${local.location}"
  resource_group_name = data.azurerm_resource_group.hub.name
}