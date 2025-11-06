#########################################################################
# Logging Configuration
#########################################################################

resource "azurerm_log_analytics_workspace" "law" {
  provider            = azurerm.env
  name                = "${local.env_config.env_name}-${local.env_config.shortname}-law"
  location            = local.env_config.location
  resource_group_name = azurerm_resource_group.mgmt.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags ]
  }
}

resource "azurerm_application_insights" "appinsights" {
  count                  = var.deployment.deploy_appinsights ? 1 : 0
  provider               = azurerm.env
  name                   = "${local.env_config.env_name}-${local.env_config.shortname}-appinsights"
  location               = local.env_config.location
  resource_group_name    = azurerm_resource_group.mgmt.name
  application_type       = "web"
  workspace_id           =  azurerm_log_analytics_workspace.law.id

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags ]
  }
}