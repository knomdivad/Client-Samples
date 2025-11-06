## Resource group for the secure spoke
resource "azurerm_resource_group" "secure_spoke" {
  name     = "${local.env_name}-${local.app_name}${local.location_shortname}-rg"
  location = local.location

  tags = local.tags
}