##############################################################
# Storage Account Configuration
##############################################################

resource "azurerm_storage_account" "stor" {
  count                    = var.deployment.deploy_storage ? 1 : 0
  provider                 = azurerm.env
  name                     = replace("${local.env_config.env_name}stor${local.env_config.shortname}", "-", "")
  resource_group_name      = azurerm_resource_group.mgmt.name
  location                 = local.env_config.location
  account_tier             = "Standard"
  account_replication_type = "GRS"

  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = true

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags,public_network_access_enabled ]
  }
}

##############################################################
# Storage Account - Private Endpoint Configuration
##############################################################

resource "azurerm_private_endpoint" "stor" {
  count               = var.deployment.deploy_storage ? 1 : 0
  provider            = azurerm.env
  name                = "${local.env_config.env_name}-blob-pe"
  location            = azurerm_resource_group.mgmt.location
  resource_group_name = azurerm_resource_group.mgmt.name
  subnet_id           = azurerm_subnet.snet["snet_pe"].id

  private_service_connection {
    name                           = "${local.env_config.env_name}-blob-psc"
    private_connection_resource_id = azurerm_storage_account.stor[0].id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

    private_dns_zone_group {
    name                 = "privatelink.blob.core.windows.net"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.pe_blob.id]
  }

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags ]
  }
}

##############################################################
# Role Assignments
##############################################################

resource "azurerm_role_assignment" "uai_storage_blob_data_contributor" {
    count                = var.deployment.deploy_storage ? 1 : 0
    provider             = azurerm.env
    scope                = azurerm_storage_account.stor[0].id
    role_definition_name = "Storage Blob Data Contributor"
    principal_id         = azurerm_user_assigned_identity.uai[0].principal_id
}