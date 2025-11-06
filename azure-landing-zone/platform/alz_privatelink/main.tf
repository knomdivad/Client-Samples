# https://registry.terraform.io/modules/Azure/avm-ptn-network-private-link-private-dns-zones/azurerm/latest
module "avm-pvtlink" {
  source  = "Azure/avm-ptn-network-private-link-private-dns-zones/azurerm"
  version = "0.16.0"

  providers = {
    azurerm = azurerm.conn
  }

  enable_telemetry                =  false
  location                        = var.deployment_region
  resource_group_creation_enabled =  true
  resource_group_name             = "rg-${local.env}"
  
  virtual_network_resource_ids_to_link_to = {
    "identity" = {
      vnet_resource_id = data.terraform_remote_state.core.outputs.ident_vnet
    }
  }
}