## Enable DDOS protection on the ABC connectivity resource group
resource "azurerm_network_ddos_protection_plan" "abc" {
  name                = "ddos-${azurerm_resource_group.abc-app["conn"].name}"
  resource_group_name = azurerm_resource_group.abc-app["conn"].name
  location            = local.location
  tags                = merge(local.tags, { project = "abc" })

  provider = azurerm.abc
}

## Enable DDOS protection on the DEF connectivity resource group
resource "azurerm_network_ddos_protection_plan" "def" {
  name                = "ddos-${azurerm_resource_group.def-app["conn"].name}"
  resource_group_name = azurerm_resource_group.def-app["conn"].name
  location            = local.location
  tags                = merge(local.tags, { project = "def" })

  provider = azurerm.def
}

# Create vnets for ABC
resource "azurerm_virtual_network" "abc" {
  for_each            = var.regions[local.region].abc_space
  name                = "vnet-abc-${each.key}-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.abc-app["conn"].name
  location            = local.location
  address_space       = each.value
  tags                = merge(local.tags, { project = "abc" })

  provider = azurerm.abc
}

# Set Private DNS
resource "azurerm_virtual_network_dns_servers" "abc" {
  for_each           = azurerm_virtual_network.abc
  virtual_network_id = each.value.id
  dns_servers        = [data.azurerm_private_dns_resolver_inbound_endpoint.dnspr.ip_configurations[0].private_ip_address]

  provider = azurerm.hub-conn
}

# Peer the ABC vnets with the hub vnet
resource "azurerm_virtual_network_peering" "abc-to-hub" {
  for_each                     = azurerm_virtual_network.abc
  name                         = "peer-${each.value.name}-to-company-hub-${local.location}"
  virtual_network_name         = each.value.name
  remote_virtual_network_id    = data.azurerm_virtual_network.hub.id
  resource_group_name          = azurerm_resource_group.abc-app["conn"].name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true

  provider = azurerm.abc
}

resource "azurerm_virtual_network_peering" "abc-from-hub" {
  for_each                     = azurerm_virtual_network.abc
  name                         = "peer-company-hub-${local.location}-to-${each.value.name}"
  virtual_network_name         = data.azurerm_virtual_network.hub.name
  remote_virtual_network_id    = each.value.id
  resource_group_name          = data.azurerm_virtual_network.hub.resource_group_name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false

  provider = azurerm.hub-conn
}

# Create vnets for DEF
resource "azurerm_virtual_network" "def" {
  for_each            = var.regions[local.region].def_space
  name                = "vnet-def-${each.key}-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.def-app["conn"].name
  location            = local.location
  address_space       = each.value
  tags                = merge(local.tags, { project = "def" })

  provider = azurerm.def
}

# Set Private DNS
resource "azurerm_virtual_network_dns_servers" "def" {
  for_each           = azurerm_virtual_network.def
  virtual_network_id = each.value.id
  dns_servers        = [data.azurerm_private_dns_resolver_inbound_endpoint.dnspr.ip_configurations[0].private_ip_address]

  provider = azurerm.hub-conn
}

# Peer the DEF vnets with the hub vnet
resource "azurerm_virtual_network_peering" "def-to-hub" {
  for_each                     = azurerm_virtual_network.def
  name                         = "peer-${each.value.name}-to-company-hub-${local.location}"
  virtual_network_name         = each.value.name
  remote_virtual_network_id    = data.azurerm_virtual_network.hub.id
  resource_group_name          = azurerm_resource_group.def-app["conn"].name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true

  provider = azurerm.def
}

resource "azurerm_virtual_network_peering" "def-from-hub" {
  for_each                     = azurerm_virtual_network.def
  name                         = "peer-company-hub-${local.location}-to-${each.value.name}"
  virtual_network_name         = data.azurerm_virtual_network.hub.name
  remote_virtual_network_id    = each.value.id
  resource_group_name          = data.azurerm_virtual_network.hub.resource_group_name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false

  provider = azurerm.hub-conn
}



# Create PE subnets
resource "azurerm_subnet" "abc-pe" {
  name                 = "snet-abc-pe-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.abc-app["conn"].name
  virtual_network_name = azurerm_virtual_network.abc["common"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.abc["common"].address_space[0], 3, 1)}"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]

  provider = azurerm.abc
}

# Create default network security group
resource "azurerm_network_security_group" "abc-pe" {
  name                = "nsg-${azurerm_subnet.abc-pe.name}"
  resource_group_name = azurerm_resource_group.abc-app["conn"].name
  location            = local.location

  provider = azurerm.abc
}

# Associate the NSG with the subnet
resource "azurerm_subnet_network_security_group_association" "abc-pe" {
  subnet_id                 = azurerm_subnet.abc-pe.id
  network_security_group_id = azurerm_network_security_group.abc-pe.id

  provider = azurerm.abc
}

resource "azurerm_subnet" "def-pe" {
  name                 = "snet-def-pe-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.def-app["conn"].name
  virtual_network_name = azurerm_virtual_network.def["common"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.def["common"].address_space[0], 3, 1)}"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]

  provider = azurerm.def
}

# Create default network security group
resource "azurerm_network_security_group" "def-pe" {
  name                = "nsg-${azurerm_subnet.def-pe.name}"
  resource_group_name = azurerm_resource_group.def-app["conn"].name
  location            = local.location

  provider = azurerm.def
}

# Associate the NSG with the subnet

resource "azurerm_subnet_network_security_group_association" "def-pe" {
  subnet_id                 = azurerm_subnet.def-pe.id
  network_security_group_id = azurerm_network_security_group.def-pe.id

  provider = azurerm.def
}

# Create ABC ANF subnet
resource "azurerm_subnet" "abc-anf" {
  name                 = "snet-abc-anf-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.abc-app["conn"].name
  virtual_network_name = azurerm_virtual_network.abc["common"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.abc["common"].address_space[0], 3, 0)}"]

  delegation {
    name = "anf"
    service_delegation {
      name    = "Microsoft.Netapp/volumes"
      actions = ["Microsoft.Network/networkinterfaces/*", "Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }

  provider = azurerm.abc
}

# Create default network security group
resource "azurerm_network_security_group" "abc-anf" {
  name                = "nsg-${azurerm_subnet.abc-anf.name}"
  resource_group_name = azurerm_resource_group.abc-app["conn"].name
  location            = local.location

  provider = azurerm.abc
}

# Associate the NSG with the subnet
resource "azurerm_subnet_network_security_group_association" "abc-anf" {
  subnet_id                 = azurerm_subnet.abc-anf.id
  network_security_group_id = azurerm_network_security_group.abc-anf.id

  provider = azurerm.abc
}

# Create DEF ANF subnet
resource "azurerm_subnet" "def-anf" {
  name                 = "snet-def-anf-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.def-app["conn"].name
  virtual_network_name = azurerm_virtual_network.def["common"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.def["common"].address_space[0], 3, 0)}"]

  delegation {
    name = "anf"
    service_delegation {
      name    = "Microsoft.Netapp/volumes"
      actions = ["Microsoft.Network/networkinterfaces/*", "Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }

  provider = azurerm.def
}

# Create default network security group
resource "azurerm_network_security_group" "def-anf" {
  name                = "nsg-${azurerm_subnet.def-anf.name}"
  resource_group_name = azurerm_resource_group.def-app["conn"].name
  location            = local.location

  provider = azurerm.def
}

# Associate the NSG with the subnet
resource "azurerm_subnet_network_security_group_association" "def-anf" {
  subnet_id                 = azurerm_subnet.def-anf.id
  network_security_group_id = azurerm_network_security_group.def-anf.id

  provider = azurerm.abc
}

# Create ABC AKS node pool subnets
resource "azurerm_subnet" "abc-aks" {
  for_each             = toset(local.node_pools)
  name                 = "snet-abc-aks-${each.key}-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.abc-app["conn"].name
  virtual_network_name = azurerm_virtual_network.abc["aks"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.abc["aks"].address_space[0], 3, index(local.node_pools, each.key))}"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]

  provider = azurerm.abc
}

# Create and associate default NSG for each abc-aks subnet
resource "azurerm_network_security_group" "abc-aks" {
  for_each            = toset(local.node_pools)
  name                = "nsg-${azurerm_subnet.abc-aks[each.key].name}"
  resource_group_name = azurerm_resource_group.abc-app["conn"].name
  location            = local.location

  provider = azurerm.abc
}

resource "azurerm_subnet_network_security_group_association" "abc-aks" {
  for_each                  = toset(local.node_pools)
  subnet_id                 = azurerm_subnet.abc-aks[each.key].id
  network_security_group_id = azurerm_network_security_group.abc-aks[each.key].id

  provider = azurerm.abc
}

# Create DEF AKS node pool subnets
resource "azurerm_subnet" "def-aks" {
  for_each             = toset(local.node_pools)
  name                 = "snet-def-aks-${each.key}-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.def-app["conn"].name
  virtual_network_name = azurerm_virtual_network.def["aks"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.def["aks"].address_space[0], 3, index(local.node_pools, each.key))}"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]

  provider = azurerm.def
}

# Create and associate default NSG for each def-aks subnet
resource "azurerm_network_security_group" "def-aks" {
  for_each            = toset(local.node_pools)
  name                = "nsg-${azurerm_subnet.def-aks[each.key].name}"
  resource_group_name = azurerm_resource_group.def-app["conn"].name
  location            = local.location

  provider = azurerm.def
}

resource "azurerm_subnet_network_security_group_association" "def-aks" {
  for_each                  = toset(local.node_pools)
  subnet_id                 = azurerm_subnet.def-aks[each.key].id
  network_security_group_id = azurerm_network_security_group.def-aks[each.key].id

  provider = azurerm.def
}

# Create DEF AKS2 node pool subnets
resource "azurerm_subnet" "def-aks2" {
  for_each             = toset(local.def_nodes)
  name                 = "snet-def-aks-${each.key}-prd-${local.short_location}"
  resource_group_name  = azurerm_resource_group.def-app["conn"].name
  virtual_network_name = azurerm_virtual_network.def["aks"].name
  address_prefixes     = ["${cidrsubnet(azurerm_virtual_network.def["aks"].address_space[1], 3, index(local.def_nodes, each.key))}"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]

  provider = azurerm.def
}

# Create and associate default NSG for each def-aks2 subnet
resource "azurerm_network_security_group" "def-aks2" {
  for_each            = toset(local.def_nodes)
  name                = "nsg-${azurerm_subnet.def-aks2[each.key].name}"
  resource_group_name = azurerm_resource_group.def-app["conn"].name
  location            = local.location

  provider = azurerm.def
}

resource "azurerm_subnet_network_security_group_association" "def-aks2" {
  for_each                  = toset(local.def_nodes)
  subnet_id                 = azurerm_subnet.def-aks2[each.key].id
  network_security_group_id = azurerm_network_security_group.def-aks2[each.key].id

  provider = azurerm.def
}