#########################################################################
# Network Configuration
#########################################################################

resource "azurerm_virtual_network" "vnet" {
    provider = azurerm.env
    name                = "${local.env_config.env_name}-${local.env_config.shortname}-vnet"
    location            = local.env_config.location
    resource_group_name = azurerm_resource_group.conn.name
    address_space       = [local.env_cidr]

    lifecycle {
        ignore_changes = [tags]
    }
}

#####################################################################
# Subnet Network Configuration
#####################################################################

resource "azurerm_subnet" "snet" {
  provider = azurerm.env
  for_each = var.snet_config

  name                 = "${local.env_config.env_name}-${each.value.name}"
  address_prefixes     = [
    each.value.netnum == -1
      ? lookup(local.env_config, each.value.snet, local.env_config)
      : cidrsubnet(lookup(local.env_config, each.value.snet, local.env_config), var.snet_offset, each.value.netnum)
  ]
  resource_group_name  = azurerm_resource_group.conn.name
  virtual_network_name = azurerm_virtual_network.vnet.name

  dynamic "delegation" {
    for_each = try(each.value.delegations, null) != null && length(each.value.delegations) > 0 ? [1] : []
    content {
      name = "delegation-${each.value.snet}"
      service_delegation {
        name    = each.value.delegations
        actions = each.value.actions
      }
    }
  }

}

#######################################################################
# Dynamically Create Network Security Groups and Associate with Subnets
#######################################################################

resource "azurerm_network_security_group" "nsg" {
  provider = azurerm.env
  for_each = local.env_subnets

  name                = "${local.env_config.env_name}-${each.value.name}-nsg"
  location            = local.env_config.location
  resource_group_name = azurerm_resource_group.conn.name

  security_rule {
    name                       = "Allow-Internet-Outbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }

  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  
  lifecycle {
      ignore_changes = [tags]
  }
}

#####################################################################
# Associate NSGs with Subnets
#####################################################################

resource "azurerm_subnet_network_security_group_association" "nsga" {
  provider = azurerm.env
  for_each = {
    for key, value in var.snet_config : key => value
    if try(value.default_nsg, false)
  }

  subnet_id                 = azurerm_subnet.snet[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

#####################################################################
# Peering Network Configuration Environment
#####################################################################

resource "azurerm_virtual_hub_connection" "hub-peer" {
    provider                  = azurerm.env
    name                      = "${var.deployment.env}-${var.deployment.app}-to-vwan-eus"
    virtual_hub_id            = data.azurerm_virtual_hub.vwan-vhub.id
    remote_virtual_network_id = azurerm_virtual_network.vnet.id
}