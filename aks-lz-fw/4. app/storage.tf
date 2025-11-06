## Create random of 4 characters
#resource "random_string" "abc-stor" {
#  length  = 4
#  special = false
#  upper   = false
#}
#
#resource "random_string" "def-stor" {
#  length  = 4
#  special = false
#  upper   = false
#}
#
## Storage account for AKS
#resource "azurerm_storage_account" "abc-aks" {
#  name                     = "stabcaksprd${local.short_location}${random_string.abc-stor.result}"
#  resource_group_name      = azurerm_resource_group.abc-app["stor"].name
#  location                 = local.location
#  account_tier             = "Standard"
#  account_replication_type = "LRS"
#  tags                     = merge(local.tags, { project = "abc" })
#
#  infrastructure_encryption_enabled = true
##  nfsv3_enabled                     = true
#  public_network_access_enabled     = false
#
#  network_rules {
#    default_action = "Deny"
#  }
#
#  lifecycle {
#    ignore_changes = [
#      network_rules["private_link_access"]
#    ]
#  }
#
#  provider = azurerm.abc
#}
#
#resource "azurerm_private_endpoint" "abc-stor" {
#  name                = "pe-${azurerm_storage_account.abc-aks.name}"
#  location            = local.location
#  resource_group_name = azurerm_resource_group.abc-app["stor"].name
#  subnet_id           = azurerm_subnet.abc-pe.id
#  tags                = local.tags
#
#  private_service_connection {
#    name                           = azurerm_storage_account.abc-aks.name
#    private_connection_resource_id = azurerm_storage_account.abc-aks.id
#    is_manual_connection           = false
#    subresource_names              = ["file"]
#  }
#
#  private_dns_zone_group {
#    name                 = "privatelink.file.core.windows.net"
#    private_dns_zone_ids = [data.azurerm_private_dns_zone.file.id]
#  }
#
#  depends_on = [azurerm_storage_account.abc-aks]
#
#  provider = azurerm.abc
#}
#
## Store access key for ABC storage account in ABC key vault
#resource "azurerm_key_vault_secret" "abc-aks-key" {
#  name         = "${azurerm_storage_account.abc-aks.name}-primary-access-key"
#  value        = azurerm_storage_account.abc-aks.primary_access_key
#  key_vault_id = azurerm_key_vault.abc.id
#
#  provider = azurerm.abc
#}
#
## Store connection string for ABC storage account in ABC key vault
#resource "azurerm_key_vault_secret" "abc-aks-conn-str" {
#  name         = "${azurerm_storage_account.abc-aks.name}-connection-string"
#  value        = azurerm_storage_account.abc-aks.primary_connection_string
#  key_vault_id = azurerm_key_vault.abc.id
#
#  provider = azurerm.abc
#}
#
#resource "azurerm_storage_account" "def-aks" {
#  name                     = "stdefaksprd${local.short_location}${random_string.def-stor.result}"
#  resource_group_name      = azurerm_resource_group.def-app["stor"].name
#  location                 = local.location
#  account_tier             = "Standard"
#  account_replication_type = "LRS"
#  tags                     = merge(local.tags, { project = "def" })
#
#  infrastructure_encryption_enabled = true
##  nfsv3_enabled                     = true
#  public_network_access_enabled     = false
#
#  network_rules {
#    default_action = "Deny"
#  }
#
#  lifecycle {
#    ignore_changes = [
#      network_rules["private_link_access"]
#    ]
#  }
#
#  provider = azurerm.def
#}
#
#resource "azurerm_private_endpoint" "def-stor" {
#  name                = "pe-${azurerm_storage_account.def-aks.name}"
#  location            = local.location
#  resource_group_name = azurerm_resource_group.def-app["stor"].name
#  subnet_id           = azurerm_subnet.def-pe.id
#  tags                = local.tags
#
#  private_service_connection {
#    name                           = azurerm_storage_account.def-aks.name
#    private_connection_resource_id = azurerm_storage_account.def-aks.id
#    is_manual_connection           = false
#    subresource_names              = ["file"]
#  }
#
#  private_dns_zone_group {
#    name                 = "privatelink.file.core.windows.net"
#    private_dns_zone_ids = [data.azurerm_private_dns_zone.file.id]
#  }
#
#  depends_on = [azurerm_storage_account.def-aks]
#
#  provider = azurerm.def
#}
#
## Store access key for DEF storage account in DEF key vault
#resource "azurerm_key_vault_secret" "def-aks-key" {
#  name         = "${azurerm_storage_account.def-aks.name}-primary-access-key"
#  value        = azurerm_storage_account.def-aks.primary_access_key
#  key_vault_id = azurerm_key_vault.def.id
#
#  provider = azurerm.def
#}
#
## Store connection string for DEF storage account in DEF key vault
#resource "azurerm_key_vault_secret" "def-aks-conn-str" {
#  name         = "${azurerm_storage_account.def-aks.name}-connection-string"
#  value        = azurerm_storage_account.def-aks.primary_connection_string
#  key_vault_id = azurerm_key_vault.def.id
#
#  provider = azurerm.def
#}