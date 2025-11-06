##############################################
# Connectivity Network Configuration
##############################################
resource "azurerm_virtual_network" "vnet" {
    provider            = azurerm.conn
    name                = "vnet-${local.env_name}"
    address_space       = [local.vnet_cidr]
    location            = local.deployment.location
    resource_group_name = local.resource_group_name

    lifecycle {
        ignore_changes = [tags]
    }
}

resource "azurerm_subnet" "gw_subnet" {
    provider             = azurerm.conn
    name                 = "GatewaySubnet"
    resource_group_name  = local.resource_group_name
    virtual_network_name = azurerm_virtual_network.vnet.name
    address_prefixes     = [cidrsubnet(local.vnet_cidr,1,0)]
}

# #####################################################################
# # Identity Peering
# #####################################################################

# data "azurerm_virtual_network" "ident-vnet" {
#   provider            = azurerm.identity
#   name                = "vnet-alz-${local.environment.location_shortname}-ident"
#   resource_group_name = "rg-alz-${local.environment.location_shortname}-ident"
# }

# resource "azurerm_virtual_hub_connection" "ident-to-vwan" {
#     provider                  = azurerm.conn
#     name                      = "ident-to-vwan-${local.environment.location_shortname}"
#     virtual_hub_id            = module.avm-ptn-virtualwan.virtual_hub_resource_ids[local.virtual_hub_key]
#     remote_virtual_network_id = data.azurerm_virtual_network.ident-vnet.id

#     depends_on = [ module.avm-ptn-virtualwan ]
# }