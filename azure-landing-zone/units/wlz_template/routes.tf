#########################################################################
# Routing configurations
#########################################################################

resource "azurerm_route_table" "sqlmi" {
  count                         = var.deployment.deploy_sqlmi ? 1 : 0
  provider                      = azurerm.env
  name                          = "${local.env_config.env_name}-${local.env_config.shortname}-sqlmi-rt"
  location                      = local.env_config.location
  resource_group_name           = azurerm_resource_group.conn.name
  bgp_route_propagation_enabled = true
  
  lifecycle {
      ignore_changes = [tags,route]
  }
}
resource "azurerm_subnet_route_table_association" "sqlmi_rta" {
  count          = var.deployment.deploy_sqlmi ? 1 : 0
  provider       = azurerm.env
  subnet_id      = azurerm_subnet.snet["snet_db"].id
  route_table_id = azurerm_route_table.sqlmi[0].id
}

# ########################################################################
# # New - Network Configuration Routes
# ########################################################################

# resource "azurerm_route_table" "default-rt" {
#   provider            = azurerm.env
#   name                = "${local.env_config.env_name}-${local.env_config.shortname}-rt"
#   location            = local.env_config.location
#   resource_group_name = azurerm_resource_group.conn.name

#   route {
#     name                   = "Default"
#     address_prefix         = "0.0.0.0/0"
#     next_hop_type          = "VirtualAppliance"
#     next_hop_in_ip_address = var.next_hop[local.env_config.shortname].fw_vip
#   }

#   bgp_route_propagation_enabled = false

#   lifecycle {
#     ignore_changes = [tags]
#   }
# }

# resource "azurerm_subnet_route_table_association" "snet_rt_assoc" {
#     provider       = azurerm.env
#     for_each       = { for k, v in azurerm_subnet.snet : k => v if k != "snet_db" }
#     subnet_id      = each.value.id
#     route_table_id = azurerm_route_table.default-rt.id
# }