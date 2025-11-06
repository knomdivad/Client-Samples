##############################################################
# Container Registry
##############################################################

resource "azurerm_container_registry" "acr" {
  provider            = azurerm.env
  name                = replace("${local.env_config.env_name}acr${local.env_config.shortname}", "-", "")
  resource_group_name = azurerm_resource_group.mgmt.name
  location            = local.env_config.location
  sku                 = "Premium"
  admin_enabled       = false

  tags     = merge(
               local.env_tags,
               {"Environment" = var.deployment.env}
  )
  lifecycle {
    ignore_changes = [ tags ]
  }
}

resource "azurerm_private_endpoint" "acr" {
    provider            = azurerm.env
    name                = "${azurerm_container_registry.acr.name}-pe"
    location            = azurerm_container_registry.acr.location
    resource_group_name = azurerm_container_registry.acr.resource_group_name
    subnet_id           = azurerm_subnet.snet["snet_pe"].id

    private_service_connection {
        name                           = "${azurerm_container_registry.acr.name}-psc"
        private_connection_resource_id = azurerm_container_registry.acr.id
        subresource_names              = ["registry"]
        is_manual_connection           = false
    }

    private_dns_zone_group {
    name                 = "privatelink.azurecr.io"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.pe_acr.id]
  }

    tags = merge(
        local.env_tags,
        {"Environment" = var.deployment.env}
    )
}