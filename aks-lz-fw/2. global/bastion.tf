# Create a bastion host
resource "azurerm_bastion_host" "this" {
  name                = "bas-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.bastion.name
  location            = local.location
  tags                = local.tags

  sku               = "Standard"
  tunneling_enabled = true

  ip_configuration {
    name                 = "ipconfig1"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }

  provider = azurerm.hub-conn
}