#########################################
# Create private DNS resolver
#########################################

resource "azurerm_private_dns_resolver" "this" {
  provider            = azurerm.identity
  name                = "${local.env_name}${local.location_shortname}-dnspr"
  resource_group_name = azurerm_resource_group.identity.name
  location            = local.deployment.location
  virtual_network_id  = azurerm_virtual_network.identity.id

  tags = local.tags
  lifecycle {
    ignore_changes = [tags]
  }
}
##################################################
# Create a private DNS resolver inbound endpoint
##################################################

resource "azurerm_private_dns_resolver_inbound_endpoint" "this" {
  provider                = azurerm.identity
  name                    = "${local.env_name}-dnspr-in"
  location                = local.deployment.location
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id

  ip_configurations {
    private_ip_allocation_method = "Static"
    private_ip_address           = cidrhost(azurerm_subnet.dnspr_in.address_prefixes[0], 5)
    subnet_id                    = azurerm_subnet.dnspr_in.id
  }
  lifecycle {
    ignore_changes = [tags]
  }
  tags = local.tags
}