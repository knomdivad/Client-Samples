# User assigned identity for AKS
resource "azurerm_user_assigned_identity" "abc-aks" {
  name                = "uaid-aks-abc-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.abc-app["aks"].name
  location            = local.location
  tags                = merge(local.tags, { project = "abc" })

  provider = azurerm.abc
}

# Assign role to the user assigned identity for DNS zone
resource "azurerm_role_assignment" "abc-dns" {
  scope                = data.azurerm_private_dns_zone.aks.id
  role_definition_name = "Private DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.abc-aks.principal_id

  provider = azurerm.hub-conn
}

# Assign role to the user assigned identity for virtual network
resource "azurerm_role_assignment" "abc-anf" {
  scope                = azurerm_netapp_account.abc-anf.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.abc-aks.principal_id

  provider = azurerm.abc
}

# Assign role to the user assigned identity for virtual network
resource "azurerm_role_assignment" "abc-vnet" {
  scope                = azurerm_virtual_network.abc["aks"].id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.abc-aks.principal_id

  provider = azurerm.hub-conn
}

# ABC AKS cluster
resource "azurerm_kubernetes_cluster" "abc" {
  name                = "aks-abc-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.abc-app["aks"].name
  location            = local.location
  tags                = merge(local.tags, { project = "abc" })

  azure_policy_enabled      = true
  automatic_channel_upgrade = "node-image"
  dns_prefix                = "aksabc${var.environment}${local.short_location}"
  local_account_disabled    = false
  node_os_channel_upgrade   = "NodeImage"
  node_resource_group       = "mrg-${azurerm_resource_group.abc-app["aks"].name}"
  private_cluster_enabled   = true
  private_dns_zone_id       = data.azurerm_private_dns_zone.aks.id
  sku_tier                  = "Standard"
  kubernetes_version        = "1.28.10"

  azure_active_directory_role_based_access_control {
    managed            = true
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  default_node_pool {
    name           = "system"
    node_count     = 3
    os_sku         = "AzureLinux"
    vm_size        = "Standard_D2ads_v5"
    vnet_subnet_id = azurerm_subnet.abc-aks["common"].id
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.abc-aks.id]
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
  }

  lifecycle {
    ignore_changes = [
      default_node_pool[0].upgrade_settings,
      microsoft_defender
    ]
  }

  provider = azurerm.abc
}

# User assigned identity for AKS
resource "azurerm_user_assigned_identity" "def-aks" {
  name                = "uaid-aks-def-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.def-app["aks"].name
  location            = local.location
  tags                = merge(local.tags, { project = "def" })

  provider = azurerm.def
}

# Assign role to the user assigned identity for DNS zone
resource "azurerm_role_assignment" "def-dns" {
  scope                = data.azurerm_private_dns_zone.aks.id
  role_definition_name = "Private DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.def-aks.principal_id

  provider = azurerm.hub-conn
}

# Assign role to the user assigned identity for virtual network
resource "azurerm_role_assignment" "def-vnet" {
  scope                = azurerm_virtual_network.def["aks"].id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.def-aks.principal_id

  provider = azurerm.hub-conn
}

# Assign role to the user assigned identity for virtual network
resource "azurerm_role_assignment" "def-anf" {
  scope                = azurerm_netapp_account.def-anf.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.def-aks.principal_id

  provider = azurerm.abc
}

# DEF AKS cluster
resource "azurerm_kubernetes_cluster" "def" {
  name                = "aks-def-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.def-app["aks"].name
  location            = local.location
  tags                = merge(local.tags, { project = "def" })

  azure_policy_enabled      = true
  automatic_channel_upgrade = "node-image"
  dns_prefix                = "aksdef${var.environment}${local.short_location}"
  #  http_application_routing_enabled    = true
  local_account_disabled  = false
  node_os_channel_upgrade = "NodeImage"
  node_resource_group     = "mrg-${azurerm_resource_group.def-app["aks"].name}"
  private_cluster_enabled = true
  private_dns_zone_id     = data.azurerm_private_dns_zone.aks.id
  sku_tier                = "Standard"
  kubernetes_version      = "1.28.10"

  azure_active_directory_role_based_access_control {
    managed            = true
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  default_node_pool {
    name           = "system"
    node_count     = 3
    os_sku         = "AzureLinux"
    vm_size        = "Standard_D2ads_v5"
    vnet_subnet_id = azurerm_subnet.def-aks["common"].id
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.def-aks.id]
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
  }

  lifecycle {
    ignore_changes = [
      default_node_pool[0].upgrade_settings,
      microsoft_defender
    ]
  }

  provider = azurerm.def
}

