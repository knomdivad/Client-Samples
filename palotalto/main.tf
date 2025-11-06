# Random string to ensure storage account has unique name
resource "random_string" "unique_id" {
  length  = 4
  special = false
  upper   = false
}

# Generate a random password.
resource "random_password" "pwd" {
  length           = 16
  min_lower        = 16 - 4
  min_numeric      = 1
  min_special      = 1
  min_upper        = 1
  override_special = "_%@"
}

# Manage the network required for the topology.
module "vnet" {
  source = "PaloAltoNetworks/vmseries-modules/azurerm//modules/vnet"

  for_each = local.vnets

  name                   = each.value.name
  name_prefix            = local.app_name
  create_virtual_network = true
  resource_group_name    = azurerm_resource_group.secure_spoke.name
  location               = local.location

  address_space = try(each.value.create_virtual_network, true) ? each.value.address_space : []

  create_subnets = try(each.value.create_subnets, true)
  subnets        = each.value.subnets

  network_security_groups = try(each.value.network_security_groups, {})
  route_tables            = try(each.value.route_tables, {})

  tags = local.tags
}

# Connect the vnet to the virtual hub
resource "azurerm_virtual_hub_connection" "hub" {
  name                      = "${local.env_name}-${local.app_name}to-vwan-${local.location_shortname}"
  virtual_hub_id            = data.azurerm_virtual_hub.vwan.id
  remote_virtual_network_id = module.vnet.secure_spoke.virtual_network_id
}

# create load balancers, both internal and external
module "load_balancer" {
  source = "PaloAltoNetworks/vmseries-modules/azurerm//modules/loadbalancer"

  for_each = local.load_balancers

  name                = each.value.name
  location            = local.location
  resource_group_name = azurerm_resource_group.secure_spoke.name
  enable_zones        = true
  avzones             = try(each.value.avzones, null)

  network_security_group_name = try(
    "${local.app_name}${local.vnets[each.value.nsg_vnet_key].network_security_groups[each.value.nsg_key].name}",
    each.value.network_security_group_name,
    null
  )
  # network_security_group_name          = try(each.value.network_security_group_name, null)
  network_security_resource_group_name = try(
    local.vnets[each.value.nsg_vnet_key].resource_group_name,
    each.value.network_security_group_rg_name,
    null
  )
  network_security_allow_source_ips = try(each.value.network_security_allow_source_ips, [])

  frontend_ips = {
    for k, v in each.value.frontend_ips : k => {
      create_public_ip         = try(v.create_public_ip, false)
      public_ip_name           = try(v.public_ip_name, null)
      public_ip_resource_group = try(v.public_ip_resource_group, null)
      private_ip_address       = try(v.private_ip_address, null)
      subnet_id                = try(module.vnet[v.vnet_key].subnet_ids[v.subnet_key], null)
      in_rules                 = try(v.in_rules, {})
      out_rules                = try(v.out_rules, {})
    }
  }

  tags       = local.tags
  depends_on = [module.vnet]
}

# This module uploads the bootstrap files that are called by the VMs
module "bootstrap" {
  source = "PaloAltoNetworks/vmseries-modules/azurerm//modules/bootstrap"

  create_storage_account = true
  name                   = "${local.env_name}${local.st_app_name}${local.location_shortname}01"
  storage_share_name     = "fwbootstrap"
  resource_group_name    = azurerm_resource_group.secure_spoke.name
  location               = local.location
  tags                   = local.tags
  files                  = local.files
  storage_acl            = false
}

module "vmseries" {
  source = "PaloAltoNetworks/vmseries-modules/azurerm//modules/vmseries"

  for_each = local.vmseries

  location            = local.location
  resource_group_name = azurerm_resource_group.secure_spoke.name

  name        = each.value.name
  username    = "pfwadmin"
  password    = random_password.pwd.result
  img_version = local.vmseries_version
  img_sku     = local.fw_image_sku
  vm_size     = local.vmseries_vm_size

  enable_zones = true
  avzone       = each.value.avzone
  bootstrap_options = try(
    each.value.bootstrap_options,
    join(",", [
      "storage-account=${module.bootstrap[each.value.bootstrap_storage.name].storage_account.name}",
      "access-key=${module.bootstrap[each.value.bootstrap_storage.name].storage_account.primary_access_key}",
      "file-share=${each.key}",
      "share-directory=None"
    ]),
    ""
  )

  interfaces = [for v in each.value.interfaces : {
    name                     = "${each.value.name}-${v.name}"
    subnet_id                = try(module.vnet[each.value.vnet_key].subnet_ids[v.subnet_key], null)
    create_public_ip         = try(v.create_pip, false)
    public_ip_name           = try(v.public_ip_name, null)
    public_ip_resource_group = try(v.public_ip_resource_group, null)
    enable_backend_pool      = can(v.load_balancer_key) ? true : false
    lb_backend_pool_id       = try(module.load_balancer[v.load_balancer_key].backend_pool_id, null)
    private_ip_address       = try(v.private_ip_address, null)
  }]

  tags = local.tags
  depends_on = [
    module.vnet,
    module.bootstrap
  ]
}

module "appgw" {
  source = "PaloAltoNetworks/vmseries-modules/azurerm//modules/appgw"

  for_each = local.appgws

  name                = each.value.name
  resource_group_name = azurerm_resource_group.secure_spoke.name
  location            = local.location
  subnet_id           = module.vnet[each.value.vnet_key].subnet_ids[each.value.subnet_key]

  managed_identities = try(each.value.managed_identities, null)
  waf_enabled        = try(each.value.waf_enabled, false)
  capacity           = try(each.value.capacity, null)
  capacity_min       = try(each.value.capacity_min, null)
  capacity_max       = try(each.value.capacity_max, null)
  enable_http2       = try(each.value.enable_http2, null)
  zones              = try(each.value.zones, null)

  vmseries_ips = [for k, v in local.vmseries : module.vmseries[k].interfaces[
    "${v.name}-${each.value.vmseries_public_nic_name}"
  ].private_ip_address if try(v.add_to_appgw_backend, false)]

  rules = each.value.rules

  ssl_policy_type                 = try(each.value.ssl_policy_type, null)
  ssl_policy_name                 = try(each.value.ssl_policy_name, null)
  ssl_policy_min_protocol_version = try(each.value.ssl_policy_min_protocol_version, null)
  ssl_policy_cipher_suites        = try(each.value.ssl_policy_cipher_suites, [])
  ssl_profiles                    = try(each.value.ssl_profiles, {})

  tags       = local.tags
  depends_on = [module.vmseries]
}