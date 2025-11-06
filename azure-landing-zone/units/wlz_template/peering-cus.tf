#####################################################################
# Peering Network Configuration Environment - hub peer
#####################################################################

resource "azurerm_virtual_hub_connection" "hub-peer" {
    provider                  = azurerm.env
    count                     = local.env_config.shortname == "cus" ? 1 : 0
    name                      = "${var.deployment.env}-${var.deployment.app}-to-vwan-cus"
    virtual_hub_id            = data.azurerm_virtual_hub.vhub-cus.id
    remote_virtual_network_id = azurerm_virtual_network.vnet.id
}

#####################################################################
# Peering Network Configuration Environment-Secure Spoke
#####################################################################

# resource "azurerm_virtual_network_peering" "peer_to_secure_spoke_eus" {
#   provider                  = azurerm.env
#   count                     = local.env_config.shortname == "eus" ? 1 : 0
#   name                      = "${var.deployment.env}-${var.deployment.app}-to-scrspk-eus"
#   resource_group_name       = azurerm_resource_group.conn.name
#   virtual_network_name      = azurerm_virtual_network.vnet.name
#   remote_virtual_network_id = data.azurerm_virtual_network.secure-spoke-eus.id

#   allow_virtual_network_access = true
#   allow_forwarded_traffic      = true
#   allow_gateway_transit        = false
#   use_remote_gateways          = false
# }
# resource "azurerm_virtual_network_peering" "peer_to_hub" {
#   provider                  = azurerm.vwan
#   count                     = local.env_config.shortname == "eus" ? 1 : 0
#   name                      = "scrspk-eus-to-${var.deployment.env}-${var.deployment.app}"
#   resource_group_name       = data.azurerm_virtual_network.secure-spoke-eus.resource_group_name
#   virtual_network_name      = data.azurerm_virtual_network.secure-spoke-eus.name
#   remote_virtual_network_id = azurerm_virtual_network.vnet.id

#   allow_virtual_network_access = true
#   allow_forwarded_traffic      = true
#   allow_gateway_transit        = false
#   use_remote_gateways          = false
# }

# #####################################################################
# # Peering Network Configuration Environment-VWAN
# #####################################################################
# resource "azurerm_virtual_hub_route_table_route" "vwan-route-eus" {
#   provider          = azurerm.env
#   count             = local.env_config.shortname == "eus" ? 1 : 0
#   name              ="${var.deployment.env}-${var.deployment.app}-vhub-rt"
#   route_table_id    = data.azurerm_virtual_hub.vhub-eus.default_route_table_id
#   destinations      = [local.env_cidr]
#   destinations_type = "CIDR"
#   next_hop          = data.azurerm_virtual_hub_connection.vhub-conn-eus.id
# }