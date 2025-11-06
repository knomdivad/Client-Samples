# Get current user details
data "azurerm_client_config" "current" {}

# Get the resource group for the hub connectivity resources
data "azurerm_resource_group" "hub-conn" {
  name = "company-connectivity-${local.location}"

  provider = azurerm.hub-conn
}

# Get hub vnet
data "azurerm_virtual_network" "hub" {
  name                = "company-hub-${local.location}"
  resource_group_name = "company-connectivity-${local.location}"

  provider = azurerm.hub-conn
}

# Get hub vnet Private DNS resolver frontend IP
data "azurerm_private_dns_resolver" "this" {
  name                = "dnspr-company-${var.environment}-${local.short_location}"
  resource_group_name = "company-dns"

  provider = azurerm.hub-conn
}

data "azurerm_private_dns_resolver_inbound_endpoint" "dnspr" {
  name                    = "in-company-${var.environment}-${local.short_location}"
  private_dns_resolver_id = data.azurerm_private_dns_resolver.this.id

  provider = azurerm.hub-conn
}

# Get storage file DNS zone
data "azurerm_private_dns_zone" "file" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "company-dns"

  provider = azurerm.hub-conn
}

# Get storage key vault DNS zone
data "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = "company-dns"

  provider = azurerm.hub-conn
}

# Get AKS DNS zone
data "azurerm_private_dns_zone" "aks" {
  name                = "privatelink.${local.location}.azmk8s.io"
  resource_group_name = "company-dns"

  provider = azurerm.hub-conn
}