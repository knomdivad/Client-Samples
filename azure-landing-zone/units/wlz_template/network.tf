#########################################################################
# Network Configuration
#########################################################################

resource "azurerm_virtual_network" "vnet" {
    provider = azurerm.env
    name                = "${local.env_config.env_name}-${local.env_config.shortname}-vnet"
    location            = local.env_config.location
    resource_group_name = azurerm_resource_group.conn.name
    address_space       = [local.env_cidr]
    # dns_servers         = local.env_config.dns_vnet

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
      name = "delegation-${each.value.name}"
      service_delegation {
        name    = each.value.delegations
        actions = each.value.actions
      }
    }
  }

  lifecycle {
    replace_triggered_by = [
      azurerm_virtual_network.vnet.address_space
    ]
    # ignore_changes = [delegation]
  }
}

########################################################################
# Dynamically Create Network Security Groups and Associate with Subnets
########################################################################

resource "azurerm_network_security_group" "nsg_default" {
  provider = azurerm.env
  for_each = var.snet_config

  name                = "${local.env_config.env_name}-${each.value.name}-nsg"
  location            = local.env_config.location
  resource_group_name = azurerm_resource_group.conn.name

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
  network_security_group_id = azurerm_network_security_group.nsg_default[each.key].id
}