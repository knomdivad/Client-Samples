# Get the current client configuration
data "azurerm_client_config" "current" {}

# Core configuration

module "alz" {
  source  = "Azure/caf-enterprise-scale/azurerm"
  version = "6.0.0"

  providers = {
    azurerm              = azurerm
    azurerm.connectivity = azurerm
    azurerm.management   = azurerm
  }

  # Base configuration settings
  root_parent_id   = data.azurerm_client_config.current.tenant_id
  root_id          = var.root_id
  root_name        = var.root_name
  library_path     = "${path.module}/lib"
  default_location = var.primary_location

  # Enable creation of the core resources
  deploy_core_landing_zones = true
  deploy_corp_landing_zones  = false

  # Customize corp landing zone
  subscription_id_overrides = {
    corp = ["place_other_sub_ids_here"]
  }

  # Configuration settings for identity 
  deploy_identity_resources    = true
  configure_identity_resources = local.configure_identity_resources
  subscription_id_identity     = var.subscription_id_identity

  # Do not create connectivity resources in this module
  deploy_connectivity_resources    = false
  configure_connectivity_resources = data.terraform_remote_state.connectivity.outputs.configuration
  subscription_id_connectivity     = data.terraform_remote_state.connectivity.outputs.subscription_id

  # Do not create management resources in this module
  deploy_management_resources    = false
  configure_management_resources = data.terraform_remote_state.management.outputs.configuration
  subscription_id_management     = data.terraform_remote_state.management.outputs.subscription_id
}