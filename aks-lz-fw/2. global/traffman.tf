## Generate random string to ensure unique naming of the Traffic Manager Profile Relative Name
resource "random_string" "random" {
  length  = 6
  special = false
}

## The base Traffic Manager Profile for each environment is created here by terraform
resource "azurerm_traffic_manager_profile" "abc" {
  count                  = terraform.workspace == "central" ? 1 : 0
  name                   = "traf-abc-${var.environment}-${local.short_location}"
  resource_group_name    = data.azurerm_resource_group.hub.name
  traffic_routing_method = "Priority"
  traffic_view_enabled   = true
  tags                   = local.tags

  dns_config {
    relative_name = "abc-${var.environment}-${random_string.random.result}"
    ttl           = 20
  }

  monitor_config {
    protocol                     = "HTTPS"
    port                         = 443
    path                         = "/"
    interval_in_seconds          = 10
    timeout_in_seconds           = 5
    tolerated_number_of_failures = 3

    custom_header {
      name  = "host"
      value = "apache.youthjeunesse.ca"
    }
  }
  lifecycle {
    ignore_changes = [dns_config]
  }

  provider = azurerm.hub-conn
}

resource "azurerm_traffic_manager_profile" "def" {
  count                  = terraform.workspace == "central" ? 1 : 0
  name                   = "traf-def-${var.environment}-${local.short_location}"
  resource_group_name    = data.azurerm_resource_group.hub.name
  traffic_routing_method = "Priority"
  traffic_view_enabled   = true
  tags                   = local.tags

  dns_config {
    relative_name = "def-${var.environment}-${random_string.random.result}"
    ttl           = 20
  }

  monitor_config {
    protocol                     = "HTTPS"
    port                         = 443
    path                         = "/"
    interval_in_seconds          = 10
    timeout_in_seconds           = 5
    tolerated_number_of_failures = 3

    custom_header {
      name  = "host"
      value = "apache.youth-insight.ca"
    }
  }
  lifecycle {
    ignore_changes = [dns_config]
  }

  provider = azurerm.hub-conn
}