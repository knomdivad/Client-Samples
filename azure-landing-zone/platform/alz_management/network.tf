#########################################################################
# Network Configuration
#########################################################################

resource "azurerm_resource_group" "mgmt-conn" {
  provider = azurerm.management
  location = local.deployment.location
  name     = "rg-${local.env}"

  tags     = local.env_tags
}

resource "azurerm_virtual_network" "mgmt" {
  provider            = azurerm.management
  name                = "vnet-${local.env}"
  address_space       = [local.env_network_config.cidr]
  location            = local.deployment.location
  resource_group_name = azurerm_resource_group.mgmt-conn.name

  tags = local.env_tags
  
  lifecycle {
    ignore_changes = [tags]
  }
}

#####################################################################
# Subnet Network Configuration
#####################################################################

resource "azurerm_subnet" "snet" {
  provider = azurerm.management
  for_each             = local.env_subnets
  name                 = "${each.value.name}-${local.env_name}"
  address_prefixes     = [each.value.cidr]
  resource_group_name  = azurerm_resource_group.mgmt-conn.name
  virtual_network_name = azurerm_virtual_network.mgmt.name
}