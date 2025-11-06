##############################################################
# Key Vault
##############################################################
resource "azurerm_key_vault" "kv" {
  count               = var.deployment.deploy_kv ? 1 : 0
  provider            = azurerm.env
  name                = "${local.env_config.env_name}-${local.env_config.shortname}-kv"
  location            = local.env_config.location
  resource_group_name = azurerm_resource_group.mgmt.name
  sku_name           = "standard"
  tenant_id          = var.tenant_id

  purge_protection_enabled      = true
  public_network_access_enabled = false

  enabled_for_deployment          = var.kv_config.enabled_for_deployment
  enabled_for_disk_encryption     = var.kv_config.enabled_for_disk_encryption
  enabled_for_template_deployment = var.kv_config.enabled_for_template_deployment

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags,public_network_access_enabled ]
  }
}

resource "azurerm_private_endpoint" "keyvault_pe" {
    count               = var.deployment.deploy_kv ? 1 : 0
    provider            = azurerm.env
    name                = "${local.env_config.env_name}-${local.env_config.shortname}-kv-pe"
    location            = local.env_config.location
    resource_group_name = azurerm_resource_group.conn.name
    subnet_id           = azurerm_subnet.snet["snet_pe"].id

    private_service_connection {
        name                           = "${local.env_config.env_name}-${local.env_config.shortname}-kv-psc"
        private_connection_resource_id = azurerm_key_vault.kv[0].id
        subresource_names              = ["vault"]
        is_manual_connection           = false
    }

    private_dns_zone_group {
    name                 = "privatelink.vaultcore.azure.net"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.pe_kv.id]
  }

  tags = local.env_tags
  lifecycle {
    ignore_changes = [ tags ]
  }
}