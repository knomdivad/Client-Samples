# Create vnet for MGMT
resource "azurerm_virtual_network" "mgmt" {
  name                = "vnet-company-mgmt-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.global["mgmt-conn"].name
  location            = local.location
  address_space       = [local.mgmt_vnet_address]
}

# Peer the MGMT vnet with the CNC hub vnet
resource "azurerm_virtual_network_peering" "to-hub" {
  name                         = "peer-${azurerm_virtual_network.mgmt.name}-to-company-hub-${local.location}"
  virtual_network_name         = azurerm_virtual_network.mgmt.name
  remote_virtual_network_id    = data.azurerm_virtual_network.hub.id
  resource_group_name          = azurerm_resource_group.global["mgmt-conn"].name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true
}

resource "azurerm_virtual_network_peering" "from-hub" {
  name                         = "peer-company-hub-${local.location}-to-${azurerm_virtual_network.mgmt.name}"
  virtual_network_name         = data.azurerm_virtual_network.hub.name
  remote_virtual_network_id    = azurerm_virtual_network.mgmt.id
  resource_group_name          = data.azurerm_virtual_network.hub.resource_group_name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false

  provider = azurerm.hub-conn
}

# Create PE subnet
resource "azurerm_subnet" "pe" {
  count                = terraform.workspace == "central" ? 1 : 0
  name                 = "snet-company-mgmt-pe-prd-cnc"
  resource_group_name  = azurerm_resource_group.global["mgmt-conn"].name
  virtual_network_name = azurerm_virtual_network.mgmt.name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.mgmt.address_space[0], 2, 0)}"]
}

# Create Jumobox subnet
resource "azurerm_subnet" "jumpbox" {
  name                 = "snet-company-mgmt-jump-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.global["mgmt-conn"].name
  virtual_network_name = azurerm_virtual_network.mgmt.name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.mgmt.address_space[0], 2, 1)}"]
}

# Create Azure Bastion subnet at the top of the hub vnet
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = "company-connectivity-${local.location}"
  virtual_network_name = data.azurerm_virtual_network.hub.name
  address_prefixes     = ["${cidrsubnet(data.azurerm_virtual_network.hub.address_space[0], 2, 3)}"]

  provider = azurerm.hub-conn
}

# Create Virtual Network Gateway subnet in hub vnet
resource "azurerm_subnet" "vng" {
  name                 = "GatewaySubnet"
  resource_group_name  = "company-connectivity-${local.location}"
  virtual_network_name = data.azurerm_virtual_network.hub.name
  address_prefixes     = ["${cidrsubnet(data.azurerm_virtual_network.hub.address_space[0], 3, 3)}"]

  provider = azurerm.hub-conn
}

# Create Virtual Network Gateway subnet in hub vnet
resource "azurerm_subnet" "dnspr" {
  name                 = "snet-company-dnspr-${var.environment}-${local.short_location}"
  resource_group_name  = "company-connectivity-${local.location}"
  virtual_network_name = data.azurerm_virtual_network.hub.name
  address_prefixes     = ["${cidrsubnet(data.azurerm_virtual_network.hub.address_space[0], 3, 4)}"]

  delegation {
    name = "Microsoft.Network.dnsResolvers"
    service_delegation {
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      name    = "Microsoft.Network/dnsResolvers"
    }
  }

  provider = azurerm.hub-conn
}

# Create default network security group
resource "azurerm_network_security_group" "acr" {
  count               = terraform.workspace == "central" ? 1 : 0
  name                = "nsg-${azurerm_subnet.pe[0].name}"
  resource_group_name = azurerm_resource_group.global["mgmt-conn"].name
  location            = local.location
}

# Associate the NSG with the subnet
resource "azurerm_subnet_network_security_group_association" "pe" {
  count                     = terraform.workspace == "central" ? 1 : 0
  subnet_id                 = azurerm_subnet.pe[0].id
  network_security_group_id = azurerm_network_security_group.acr[0].id
}

# Create a public IP address for the bastion
resource "azurerm_public_ip" "bastion" {
  name                = "pip-bas-${var.environment}-${local.short_location}"
  resource_group_name = azurerm_resource_group.bastion.name
  location            = local.location
  allocation_method   = "Static"
  sku                 = "Standard"

  provider = azurerm.hub-conn
}

# Create a public IP address for the vng
resource "azurerm_public_ip" "vng" {
  name                = "pip-vng-${var.environment}-${local.short_location}"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  allocation_method   = "Static"
  sku                 = "Standard"

  provider = azurerm.hub-conn
}