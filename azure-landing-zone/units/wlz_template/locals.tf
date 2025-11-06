locals {
  default_tags   = data.terraform_remote_state.shared.outputs.tags
  cidr_map       = data.terraform_remote_state.shared.outputs.cidr_map
  network_config = data.terraform_remote_state.shared.outputs.network_config[var.deployment.location]

  local_tags = {
    Application  = var.deployment.app
    Environment  = var.deployment.env
    BusinessUnit = "InfraOps"
    ServiceLevel = "None"
    CostCenter   = "None"
  }

  env_tags  = merge(local.default_tags,local.local_tags)
  shortname = var.location_map[var.deployment.location]

  env_cidr  = local.cidr_map["${var.deployment.env}-${var.deployment.wlz}-${local.shortname}"]

  env_config = {
      cidr        = local.env_cidr
      env_name    = "${var.deployment.env}-${var.deployment.app}"
      shortname   = local.shortname
      location    = var.deployment.location
      subnet_24_1 = cidrsubnet(local.env_cidr, var.cidr_offset, 0) # /24
      subnet_24_2 = cidrsubnet(local.env_cidr, var.cidr_offset, 1) # /24
      dns_vnet    = local.network_config.dns_vnet
  }
}