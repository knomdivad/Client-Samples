###########################################################
# ExpressRoute Configuration for Azure Virtual WAN
###########################################################

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/express_route_port
# resource "azurerm_express_route_port" "erport" {
#     provider = azurerm.conn
#     name                = "dgs-expressroute-port"
#     resource_group_name = local.resource_group_name
#     peering_location    = "Washington DC"
#     location            = local.deployment.location
#     bandwidth_in_gbps   = 10
#     encapsulation       = "Dot1Q"

#     tags = local.env_tags

#     timeouts {
#       create = "120m"
#       read   = "120m"
#       update = "120m"
#       delete = "120m"
#     }
# }

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/express_route_circuit
# resource "azurerm_express_route_circuit" "ercircuit" {
#   provider = azurerm.conn
#   name                  = "dgs-expressroute-circuit-eus"
#   resource_group_name   = local.resource_group_name
#   location              = local.deployment.location
#   service_provider_name = "CenturyLink Cloud Connect"
#   peering_location      = "Washington DC"
#   bandwidth_in_mbps     = 10000

#   sku {
#     tier   = "Standard"
#     family = "MeteredData"
#   }
#   tags = local.env_tags

#     timeouts {
#       create = "120m"
#       read   = "120m"
#       update = "120m"
#       delete = "120m"
#     }
#   lifecycle {
#     ignore_changes = [tags]
#   }
# }
# resource "azurerm_express_route_circuit_peering" "erpeer_eus" {
#   provider = azurerm.conn
#   peering_type                  = "AzurePrivatePeering"
#   express_route_circuit_name    = azurerm_express_route_circuit.ercircuit.name
#   resource_group_name           = local.resource_group_name
#   peer_asn                      = 65001
#   primary_peer_address_prefix   = "169.254.20.208/30"
#   secondary_peer_address_prefix = "169.254.20.220/30"
#   ipv4_enabled                  = true
#   vlan_id                       = 19
# }

# https://www.lumen.com/help/en-us/naas-manager/adding-a-connection-from-your-location-to-microsoft-azure.html