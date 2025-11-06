# Get the current client configuration
data "azurerm_client_config" "current" {}

# Management configuration

module "alz" {
  source  = "Azure/caf-enterprise-scale/azurerm"
  version = "6.0.0"

  providers = {
    azurerm              = azurerm
    azurerm.connectivity = azurerm
    azurerm.management   = azurerm
  }

  # Base module configuration settings
  root_parent_id    = data.azurerm_client_config.current.tenant_id
  root_id           = var.root_id
  default_location  = var.primary_location

  # Disable creation of the core management resources
  deploy_core_landing_zones = false

  # Configuration settings for management resources
  deploy_management_resources    = true
  configure_management_resources = local.configure_management_resources
  subscription_id_management     = var.subscription_id_management
}