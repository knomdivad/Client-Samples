locals {
  default_tags  = data.terraform_remote_state.shared.outputs.tags
  cidr_map      = data.terraform_remote_state.shared.outputs.cidr_map

  local_tags = {
    Application  = var.deployment.app
    Scope        = "Operations"
  }

  env_tags= merge(local.default_tags,local.local_tags)

  env_cidr = local.cidr_map["${var.deployment.env}-${var.deployment.app}"]
  # https://jodies.de/ipcalc?host=10.205.16.0&mask1=20&mask2=24
  # Note : This is not all the way planned out and has odd order for subnets calc, very much done on the fly - dlane

  env_config = {
      env_name    = "${var.deployment.env}-${var.deployment.app}"
      shortname   = lower("${var.location_map[var.subscription_config["${var.deployment.env}-${var.deployment.app}"].location]}")
      location    = lower(var.subscription_config["${var.deployment.env}-${var.deployment.app}"].location)
      subnet_24_1 = cidrsubnet(local.env_cidr, var.cidr_offset, 0) # /24
      subnet_24_2 = cidrsubnet(local.env_cidr, var.cidr_offset, 1) # /24
      subnet_24_3 = cidrsubnet(local.env_cidr, var.cidr_offset, 2) # /24
      subnet_24_4 = cidrsubnet(local.env_cidr, var.cidr_offset, 3) # /24
      subnet_24_5 = cidrsubnet(local.env_cidr, var.cidr_offset, 4) # /24
      subnet_24_6 = cidrsubnet(local.env_cidr, var.cidr_offset, 5) # /24
  }
  network_config = {
      cidr        = local.env_cidr
      snet_ops    = local.env_config.subnet_24_1
      snet_bast   = cidrsubnet(local.env_config.subnet_24_2, 2, 0) # /26
      snet_pe     = cidrsubnet(local.env_config.subnet_24_2, 2, 1) # /26
      snet_gh     = cidrsubnet(local.env_config.subnet_24_5, 2, 0) # /26
      snet_azdo   = cidrsubnet(local.env_config.subnet_24_5, 2, 1) # /26
  }
  network_config_app = {
    snet_aks       = local.env_config.subnet_24_3
    snet_container = local.env_config.subnet_24_4
  }
}

locals {
  env_subnets = {
    for k, v in local.network_config :
    k => {
      cidr = v
      name = replace(k, "_", "-")  # transforms snet_appgw -> snet-appgw
    } if startswith(k, "snet_")
  }
}
