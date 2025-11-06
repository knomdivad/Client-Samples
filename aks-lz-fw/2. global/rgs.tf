# Create the global resource groups
resource "azurerm_resource_group" "global" {
  for_each = toset(local.global_rgs)
  name     = "rg-company-${each.key}-${var.environment}-${local.short_location}"
  location = local.location
  tags     = local.tags
}

# Resource group for Azure Bastion
resource "azurerm_resource_group" "bastion" {
  name     = "rg-company-bastion-${var.environment}-${local.short_location}"
  location = local.location
  tags     = local.tags

  provider = azurerm.hub-conn
}