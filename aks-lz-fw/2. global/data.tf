# Get DNS resource group
data "azurerm_resource_group" "dns" {
  name = "company-dns"

  provider = azurerm.hub-conn
}

# Get hub rg
data "azurerm_resource_group" "hub" {
  name = "company-connectivity-${local.location}"

  provider = azurerm.hub-conn
}

# Get the hub vnet
data "azurerm_virtual_network" "hub" {
  name                = "company-hub-${local.location}"
  resource_group_name = data.azurerm_resource_group.hub.name

  provider = azurerm.hub-conn
}

# Get Private DNS zone for event hub namespace
data "azurerm_private_dns_zone" "siem" {
  count = terraform.workspace == "central" ? 1 : 0
  name  = "privatelink.servicebus.windows.net"

  provider = azurerm.hub-conn
}

# Get log analytics workspace
data "azurerm_log_analytics_workspace" "this" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "company-la"
  resource_group_name = "company-mgmt"
}