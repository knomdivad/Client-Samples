##########################################
# Identity Networking Configuration
##########################################
resource "azurerm_resource_group" "identity" {
  provider = azurerm.identity
  location = local.deployment.location
  name     = "rg-${local.env}"

  tags    = local.env_tags
  lifecycle {
    ignore_changes = [tags]
  }
}

resource "azurerm_virtual_network" "identity" {
  provider            = azurerm.identity
  name                = "vnet-${local.env}"
  address_space       = [local.ident_cidr]
  location            = local.deployment.location
  resource_group_name = azurerm_resource_group.identity.name

  tags    = local.env_tags
  lifecycle {
    ignore_changes = [tags]
  }
}