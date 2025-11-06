###############################################################
# Resource Group Configuration
###############################################################

resource "azurerm_resource_group" "mgmt" {
  provider = azurerm.env
  name     = "${local.env_config.env_name}-mgmt-${local.env_config.shortname}-rg"
  location = local.env_config.location
  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
}

resource "azurerm_resource_group" "conn" {
  provider = azurerm.env
  name     = "${local.env_config.env_name}-conn-${local.env_config.shortname}-rg"
  location = local.env_config.location
  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
}