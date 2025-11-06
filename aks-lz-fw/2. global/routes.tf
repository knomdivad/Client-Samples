# Route table for mgmt snet
resource "azurerm_route_table" "default" {
  name                = "rt-default-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.global["mgmt-conn"].name
  location            = local.location
  tags                = local.tags

  route {
    name           = "default-to-hub"
    address_prefix = cidrsubnet(data.azurerm_virtual_network.hub.address_space[0], -7, 0)
    next_hop_type  = "VirtualNetworkGateway"
  }
}

# Associate the route table with the mgmt subnet
resource "azurerm_subnet_route_table_association" "default" {
  subnet_id      = azurerm_subnet.jumpbox.id
  route_table_id = azurerm_route_table.default.id
}