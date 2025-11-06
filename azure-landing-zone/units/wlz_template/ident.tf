##############################################################
# Managed Identities and role assignments
##############################################################

resource "azurerm_user_assigned_identity" "uai" {
  count               = var.deployment.deploy_storage ? 1 : 0
  provider            = azurerm.env
  name                = "${local.env_config.env_name}-mgmt-${local.env_config.shortname}-uai"
  resource_group_name = azurerm_resource_group.mgmt.name
  location            = local.env_config.location

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags ]
  }
}

resource "azurerm_user_assigned_identity" "uai_acr" {
  count               = var.deployment.deploy_acr ? 1 : 0
  provider            = azurerm.env
  name                = "${local.env_config.env_name}-acr-${local.env_config.shortname}-uai"
  resource_group_name = azurerm_resource_group.mgmt.name
  location            = local.env_config.location

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags ]
  }
}