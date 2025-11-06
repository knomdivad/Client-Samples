# Create Public DNS zone for youthjeunesse.ca
resource "azurerm_dns_zone" "youthjeunesse" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "abc.com"
  resource_group_name = data.azurerm_resource_group.dns.name
  tags                = local.tags

  provider = azurerm.hub-conn
}

# Create Public DNS zone for youth-insight.ca
resource "azurerm_dns_zone" "youth-insight" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "def.com"
  resource_group_name = data.azurerm_resource_group.dns.name
  tags                = local.tags

  provider = azurerm.hub-conn
}

# Private DNS resolver
resource "azurerm_private_dns_resolver" "this" {
  name                = "dnspr-company-${var.environment}-${local.short_location}"
  resource_group_name = data.azurerm_resource_group.dns.name
  location            = local.location
  virtual_network_id  = data.azurerm_virtual_network.hub.id
  tags                = local.tags

  provider = azurerm.hub-conn
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "dnspr" {
  name                    = "in-company-${var.environment}-${local.short_location}"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = local.location
  tags                    = local.tags

  ip_configurations {
    subnet_id                    = azurerm_subnet.dnspr.id
    private_ip_allocation_method = "Dynamic"
  }

  provider = azurerm.hub-conn
}

resource "azurerm_virtual_network_dns_servers" "hub" {
  virtual_network_id = data.azurerm_virtual_network.hub.id
  dns_servers        = [azurerm_private_dns_resolver_inbound_endpoint.dnspr.ip_configurations[0].private_ip_address]

  provider = azurerm.hub-conn
}

resource "azurerm_virtual_network_dns_servers" "mgmt" {
  virtual_network_id = azurerm_virtual_network.mgmt.id
  dns_servers        = [azurerm_private_dns_resolver_inbound_endpoint.dnspr.ip_configurations[0].private_ip_address]
}