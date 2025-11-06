# Create internal LB
resource "azurerm_lb" "internal" {
  name                = "lbi-asa-${local.enviornment}-${local.short_location}-01"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  tags                = local.tags

  sku = "Standard"

  frontend_ip_configuration {
    name                          = "lbi-feip-${local.enviornment}-${local.short_location}"
    subnet_id                     = azurerm_subnet.asa["in"].id
    private_ip_address_allocation = "Static"
    private_ip_address_version    = "IPv4"
    private_ip_address            = cidrhost(azurerm_subnet.asa["in"].address_prefixes[0], 6)
  }
}

# Backend pool
resource "azurerm_lb_backend_address_pool" "internal" {
  name            = "lbi-bepool-${local.enviornment}-${local.short_location}-01"
  loadbalancer_id = azurerm_lb.internal.id
}

# Health probe
resource "azurerm_lb_probe" "internal" {
  name            = "lbi-probe-${local.enviornment}-${local.short_location}-01"
  loadbalancer_id = azurerm_lb.internal.id
  protocol        = "Tcp"
  port            = "22"
}

# Load balancing rule
resource "azurerm_lb_rule" "internal" {
  name                           = "ha-asa"
  protocol                       = "All"
  frontend_port                  = 0
  backend_port                   = 0
  enable_floating_ip             = true
  frontend_ip_configuration_name = azurerm_lb.internal.frontend_ip_configuration[0].name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.internal.id]
  probe_id                       = azurerm_lb_probe.internal.id
  loadbalancer_id                = azurerm_lb.internal.id
}

# Network interfaces
resource "azurerm_network_interface_backend_address_pool_association" "in-01" {
  network_interface_id    = azurerm_network_interface.asa["in-01"].id
  ip_configuration_name   = "ipconfig"
  backend_address_pool_id = azurerm_lb_backend_address_pool.internal.id
}

resource "azurerm_network_interface_backend_address_pool_association" "in-02" {
  network_interface_id    = azurerm_network_interface.asa["in-02"].id
  ip_configuration_name   = "ipconfig"
  backend_address_pool_id = azurerm_lb_backend_address_pool.internal.id
}

# Create external LB
resource "azurerm_lb" "external" {
  name                = "lbe-asa-${local.enviornment}-${local.short_location}-01"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  tags                = local.tags

  sku = "Standard"

  frontend_ip_configuration {
    name                 = "lbe-feip-abc-${local.enviornment}-${local.short_location}"
    public_ip_address_id = azurerm_public_ip.lbe-abc.id
  }

  frontend_ip_configuration {
    name                 = "lbe-feip-def-${local.enviornment}-${local.short_location}"
    public_ip_address_id = azurerm_public_ip.lbe-def.id
  }
}

# Backend pool
resource "azurerm_lb_backend_address_pool" "external" {
  name            = "lbe-bepool-${local.enviornment}-${local.short_location}-01"
  loadbalancer_id = azurerm_lb.external.id
}

# Health probe
resource "azurerm_lb_probe" "external" {
  name            = "lbe-probe-${local.enviornment}-${local.short_location}-01"
  loadbalancer_id = azurerm_lb.external.id
  protocol        = "Tcp"
  port            = "22"
}

# Load balancing rules
resource "azurerm_lb_rule" "ext-abc" {
  name                           = "ha-abc"
  protocol                       = "Tcp"
  frontend_port                  = 443
  backend_port                   = 2000
  frontend_ip_configuration_name = azurerm_lb.external.frontend_ip_configuration[0].name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.external.id]
  probe_id                       = azurerm_lb_probe.external.id
  loadbalancer_id                = azurerm_lb.external.id
}

resource "azurerm_lb_rule" "ext-def" {
  name                           = "ha-def"
  protocol                       = "Tcp"
  frontend_port                  = 443
  backend_port                   = 2001
  frontend_ip_configuration_name = azurerm_lb.external.frontend_ip_configuration[1].name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.external.id]
  probe_id                       = azurerm_lb_probe.external.id
  loadbalancer_id                = azurerm_lb.external.id
}

# Network interfaces
resource "azurerm_network_interface_backend_address_pool_association" "out-01" {
  network_interface_id    = azurerm_network_interface.asa["out-01"].id
  ip_configuration_name   = "ipconfig"
  backend_address_pool_id = azurerm_lb_backend_address_pool.external.id
}

resource "azurerm_network_interface_backend_address_pool_association" "out-02" {
  network_interface_id    = azurerm_network_interface.asa["out-02"].id
  ip_configuration_name   = "ipconfig"
  backend_address_pool_id = azurerm_lb_backend_address_pool.external.id
}