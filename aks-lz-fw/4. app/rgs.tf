# Create the ABC app resource groups
resource "azurerm_resource_group" "abc-app" {
  for_each = toset(local.app_rgs)
  name     = "rg-abc-${each.key}-${var.environment}-${local.short_location}"
  location = local.location
  tags     = merge(local.tags, { project = "abc" })

  provider = azurerm.abc
}

# Create the DEF app resource groups
resource "azurerm_resource_group" "def-app" {
  for_each = toset(local.app_rgs)
  name     = "rg-def-${each.key}-${var.environment}-${local.short_location}"
  location = local.location
  tags     = merge(local.tags, { project = "def" })

  provider = azurerm.def
}