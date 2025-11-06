## Create FW subnets
resource "azurerm_subnet" "asa" {
  for_each             = toset(local.nics)
  name                 = "snet-asa-${each.key}-${local.enviornment}-${local.short_location}"
  resource_group_name  = data.azurerm_resource_group.hub.name
  virtual_network_name = data.azurerm_virtual_network.hub.name
  address_prefixes     = [cidrsubnet(data.azurerm_virtual_network.hub.address_space[0], 3, index(local.nics, each.key))]
}

# NSG for mgmt
resource "azurerm_network_security_group" "mgmt" {
  name                = "nsg-asa-mgmt-${local.enviornment}-${local.short_location}"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  tags                = local.tags
}

resource "azurerm_subnet_network_security_group_association" "mgmt" {
  subnet_id                 = azurerm_subnet.asa["mgmt"].id
  network_security_group_id = azurerm_network_security_group.mgmt.id
}

## Inbound ASA NSG Rule for Company

resource "azurerm_network_security_rule" "asa_mgmt" {
  name                         = "CompanyMGMT-to-ASA"
  priority                     = 125
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_ranges      = ["22", "443"]
  source_address_prefixes      = local.cbnms_addresses
  destination_address_prefixes = [azurerm_network_interface.asa["mgmt-01"].private_ip_address, azurerm_network_interface.asa["mgmt-02"].private_ip_address]
  resource_group_name          = data.azurerm_resource_group.hub.name
  network_security_group_name  = azurerm_network_security_group.mgmt.name
}

# NSG for mgmt
resource "azurerm_network_security_group" "out" {
  name                = "nsg-asa-out-${local.enviornment}-${local.short_location}"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  tags                = local.tags
}

resource "azurerm_subnet_network_security_group_association" "out" {
  subnet_id                 = azurerm_subnet.asa["out"].id
  network_security_group_id = azurerm_network_security_group.out.id
}

## Inbound ASA NSG Rule for Outside interface

resource "azurerm_network_security_rule" "asa_out" {
  name                         = "Internet-In"
  priority                     = 125
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_ranges      = ["2000", "2001"]
  source_address_prefix        = "*"
  destination_address_prefixes = [azurerm_network_interface.asa["out-01"].private_ip_address, azurerm_network_interface.asa["out-02"].private_ip_address]
  resource_group_name          = data.azurerm_resource_group.hub.name
  network_security_group_name  = azurerm_network_security_group.out.name
}

# Public address for mgmt
resource "azurerm_public_ip" "mgmt" {
  count               = 2
  name                = "pip-asa-mgmt-${local.enviornment}-${local.short_location}-0${count.index + 1}"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  sku                 = "Standard"
  allocation_method   = "Static"
  tags                = local.tags
}

#Public addresses for LB
resource "azurerm_public_ip" "lbe-abc" {
  name                = "pip-lbe-abc-${local.enviornment}-${local.short_location}-01"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  sku                 = "Standard"
  allocation_method   = "Static"
  domain_name_label   = "abc-${local.enviornment}-${local.short_location}"
  tags                = local.tags
}

resource "azurerm_public_ip" "lbe-def" {
  name                = "pip-lbe-def-${local.enviornment}-${local.short_location}-01"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  sku                 = "Standard"
  allocation_method   = "Static"
  domain_name_label   = "def-${local.enviornment}-${local.short_location}"
  tags                = local.tags
}