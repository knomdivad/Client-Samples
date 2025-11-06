# Shared Variables for All ALZ# Fetch remote state from the shared module
locals {
  deployment    = data.terraform_remote_state.shared.outputs.deployment
  environment   = data.terraform_remote_state.shared.outputs.environment
  tags          = data.terraform_remote_state.shared.outputs.tags
  env_name      = "${local.environment.env}-${var.deployment_shortnames[var.deployment_type]}-${local.environment.location_shortname}"
  # alz-vwan-cus

  network_cidr  = data.terraform_remote_state.shared.outputs.network_cidr

  local_tags = {
    Scope       = "alz-${var.deployment_shortnames[var.deployment_type]}"
  }
  env_tags= merge(local.tags,local.local_tags)
}

# Environment Locals
locals {
  resource_group_name = "rg-${local.env_name}"
  vnet_name           = "vnet-${local.env_name}"
  vwan_cidr           =  local.network_cidr.vwan_hub
  vnet_cidr           =  local.network_cidr.vwan_vnet

  virtual_hub_key     = "${local.env_name}-vhub"
  virtual_hub_name    = "vhub-${local.env_name}"
  virtual_wan_name    = "vwan-${local.env_name}"

  vpn_gateways_key   = "${local.env_name}-vhub-vpn-gw"
  vpn_gateways_name  = "vhub-vpngw-${local.env_name}"

  er_gateway_key      = "${local.env_name}-ergw"
  er_gateway_name     = "ergw-${local.env_name}"
}

# VPN Locals

locals {
  vpn_sites_key      = "${local.env_name}-vwan-vpn-site"
  vpn_sites_name     = "vwan-vpn-site-alz-vwan-${local.env_name}"
  vpn_sites_location = local.deployment.location
}