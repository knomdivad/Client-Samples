## Create resource for event hub
# Event Hub Namespace
resource "azurerm_eventhub_namespace" "siem" {
  count                         = terraform.workspace == "central" ? 1 : 0
  name                          = "evhns-company-siem-${var.environment}-${local.short_location}"
  resource_group_name           = azurerm_resource_group.global["mgmt"].name
  public_network_access_enabled = true
  location                      = local.location
  sku                           = "Standard"
  tags                          = local.tags

  network_rulesets = [
    {
      default_action = "Allow"
      trusted_service_access_enabled = true
      public_network_access_enabled = true
      ip_rule = []
      virtual_network_rule = []
    }
  ]
}

# Private endpoint for event hub
resource "azurerm_private_endpoint" "siem" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "pe-company-siem-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.global["mgmt-conn"].name
  location            = local.location
  subnet_id           = azurerm_subnet.pe[0].id
  tags                = local.tags

  private_service_connection {
    name                           = "privatesc-company-siem-${var.environment}-${local.short_location}"
    private_connection_resource_id = azurerm_eventhub_namespace.siem[0].id
    is_manual_connection           = false
    subresource_names              = ["namespace"]
  }

  private_dns_zone_group {
    name                 = "privatednszonegroup-company-siem-${var.environment}-${local.short_location}"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.siem[0].id]
  }
}

# Create Event hub for namespace
resource "azurerm_eventhub" "siem" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "evh-company-siem-${var.environment}-${local.short_location}"
  namespace_name      = azurerm_eventhub_namespace.siem[0].name
  resource_group_name = azurerm_resource_group.global["mgmt"].name
  partition_count     = 2
  message_retention   = 1
}

# Consumer group for event hub
resource "azurerm_eventhub_consumer_group" "siem" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "evhcg-company-fortisiem-01"
  eventhub_name       = azurerm_eventhub.siem[0].name
  namespace_name      = azurerm_eventhub_namespace.siem[0].name
  resource_group_name = azurerm_resource_group.global["mgmt"].name
}

# Log analytics data export rule to send data to event hub
resource "azurerm_log_analytics_data_export_rule" "siem" {
  count                   = terraform.workspace == "central" ? 1 : 0
  name                    = "law-der-company-siem-${var.environment}-${local.short_location}"
  resource_group_name     = "company-mgmt"
  workspace_resource_id   = data.azurerm_log_analytics_workspace.this[0].id
  destination_resource_id = azurerm_eventhub.siem[0].id
  table_names             = ["*"]
  enabled                 = true

  lifecycle {
    ignore_changes = [table_names]
  }
}

# Shared access policy for FortiSIEM
resource "azurerm_eventhub_namespace_authorization_rule" "siem" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "evhsap-company-fortisiem-01"
  namespace_name      = azurerm_eventhub_namespace.siem[0].name
  resource_group_name = azurerm_resource_group.global["mgmt"].name
  listen              = true
  send                = false
  manage              = false
}