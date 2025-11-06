###############################################################
# Recovery Services Vault
###############################################################

resource "azurerm_recovery_services_vault" "rsv" {
  count               = var.deployment.deploy_rsv ? 1 : 0
  provider            = azurerm.env
  name                = "${local.env_config.env_name}-${local.env_config.shortname}-rsv"
  location            = local.env_config.location
  resource_group_name = azurerm_resource_group.mgmt.name

  public_network_access_enabled = false

  sku = "Standard"

  tags = merge(
    local.env_tags,
    { "Environment" = var.deployment.env }
  )
    lifecycle {
    ignore_changes = [ tags ]
  }
}
