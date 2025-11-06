################################################
# Keyvault Create
################################################
resource "azurerm_key_vault" "keyvault" {
  provider = azurerm.management
  name                            = "kv-infraops-${local.env_name}"
  location                        = var.deployment.location
  resource_group_name             = azurerm_resource_group.infraops.name
  enabled_for_disk_encryption     = true
  enabled_for_deployment          = true
  enabled_for_template_deployment = true
  tenant_id                       = data.azurerm_client_config.current.tenant_id

  sku_name = "standard"

  # Access to spn that creates kv
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    certificate_permissions = var.keyvault_certificate_permissions
    key_permissions         = var.keyvault_key_permissions
    secret_permissions      = var.keyvault_secret_permissions
  }

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    certificate_permissions = var.keyvault_certificate_permissions
    key_permissions         = var.keyvault_key_permissions
    secret_permissions      = var.keyvault_secret_permissions
  }

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    certificate_permissions = var.keyvault_certificate_permissions
    key_permissions         = var.keyvault_key_permissions
    secret_permissions      = var.keyvault_secret_permissions
  }

  # network_acls {
  #   default_action = "Allow"
  #   bypass         = "AzureServices"
  # }

  tags = local.env_tags
  
  # lifecycle {
  #   ignore_changes = [
  #     tags,
  #   ]
  # }
}