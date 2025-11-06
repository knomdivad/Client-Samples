resource "azurerm_virtual_network_gateway" "vng" {
  name                = "vng-${var.environment}-${local.short_location}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.hub.name
  tags                = local.tags

  type     = "Vpn"
  vpn_type = "RouteBased"

  active_active = false
  enable_bgp    = false
  sku           = "VpnGw1"

  ip_configuration {
    name                          = "vng-ipconf"
    public_ip_address_id          = azurerm_public_ip.vng.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.vng.id
  }

  provider = azurerm.hub-conn
}

resource "azurerm_local_network_gateway" "lng" {
  name                = "lng-russ-${var.environment}-${local.short_location}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.hub.name
  gateway_address     = "192.197.205.95"
  address_space       = ["172.28.216.0/23"]

  provider = azurerm.hub-conn

}

resource "random_password" "vng-psk" {
  length           = 25
  special          = true
  override_special = "_%@"
}

resource "azurerm_virtual_network_gateway_connection" "vng-conn" {
  name                = "conn-russ-${var.environment}-${local.short_location}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.hub.name

  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.vng.id
  local_network_gateway_id   = azurerm_local_network_gateway.lng.id
  connection_protocol        = "IKEv2"
  dpd_timeout_seconds        = "45"

  ipsec_policy {
    dh_group         = "DHGroup14"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA256"
    pfs_group        = "PFS2048"
    sa_lifetime      = "28800"

  }

  shared_key = random_password.vng-psk.result

  provider = azurerm.hub-conn

}
