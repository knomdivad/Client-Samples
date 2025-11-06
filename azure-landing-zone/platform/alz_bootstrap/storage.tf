################################################
# Storage Account
################################################
resource "azurerm_resource_group" "infraops" {
  provider = azurerm.management
  name     = "rg-infraops-${local.env_name}"
  location = var.deployment.location
}

resource "azurerm_storage_account" "infraops" {
  provider = azurerm.management
  name                     = "infraops${var.deployment.suffix}"
  resource_group_name      = azurerm_resource_group.infraops.name
  location                 = var.deployment.location
  account_tier             = "Standard"
  account_replication_type = "GRS"

  tags = local.env_tags
}