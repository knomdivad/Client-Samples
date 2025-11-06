################################################
# Network resources for the Identity platform
################################################

resource "azurerm_subnet" "dnspr_in" {
  provider             = azurerm.identity
  name                 = "${local.env_name}-dnsprin-snet"
  resource_group_name  = azurerm_resource_group.identity.name
  virtual_network_name = azurerm_virtual_network.identity.name
  address_prefixes     = [cidrsubnet(local.ident_cidr, 1, 0)]

  delegation {
    name = "Microsoft.Network.dnsResolvers"
    service_delegation {
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      name    = "Microsoft.Network/dnsResolvers"
    }
  }

}

resource "azurerm_subnet" "dc" {
  provider             = azurerm.identity
  name                 = "${local.env_name}-dc-snet"
  resource_group_name  = azurerm_resource_group.identity.name
  virtual_network_name = azurerm_virtual_network.identity.name
  address_prefixes     = [cidrsubnet(local.ident_cidr, 1, 1)]
}

resource "azurerm_network_security_group" "dc" {
  provider            = azurerm.identity
  name                = "${local.env_name}-dc-nsg"
  location            = local.deployment.location
  resource_group_name = azurerm_resource_group.identity.name

  tags = local.env_tags
  lifecycle {
    ignore_changes = [tags]
  }
}

resource "azurerm_subnet_network_security_group_association" "dc" {
  provider                  = azurerm.identity
  subnet_id                 = azurerm_subnet.dc.id
  network_security_group_id = azurerm_network_security_group.dc.id
}

# NSG for the DNS resolver inbound endpoint
resource "azurerm_network_security_group" "dnspr_inbound" {
  provider            = azurerm.identity
  name                = "${local.env_name}dnsprin-nsg"
  location            = local.deployment.location
  resource_group_name = azurerm_resource_group.identity.name

  security_rule {
    name                       = "AllowDNSInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = "*"
    source_port_range          = "*"
    destination_address_prefix = "*"
    destination_port_range     = "53"
  }

  tags = local.env_tags
  lifecycle {
    ignore_changes = [tags]
  }
}

# Associate the NSG with the DNS resolver inbound endpoint subnet
resource "azurerm_subnet_network_security_group_association" "dnspr_inbound" {
  provider                  = azurerm.identity
  subnet_id                 = azurerm_subnet.dnspr_in.id
  network_security_group_id = azurerm_network_security_group.dnspr_inbound.id
}