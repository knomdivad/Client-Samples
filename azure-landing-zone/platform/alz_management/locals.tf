# Shared Environment Variables pull from alz_common
locals {
  deployment         = data.terraform_remote_state.shared.outputs.deployment
  env_config         = data.terraform_remote_state.shared.outputs.env_config[var.deployment_region]
  network_config     = data.terraform_remote_state.shared.outputs.network_config[var.deployment_region]
  sub_placement      = data.terraform_remote_state.shared.outputs.subscription_placement
  
  app                = local.deployment.app
  env_name           = local.env_config.env_name
  location_name      = local.env_config.location_shortname
  deployment_name    = var.deployment_shortnames[var.deployment_type]

  env                = "${local.deployment.app}-${local.location_name}-${local.deployment_name}"

  tags          = data.terraform_remote_state.shared.outputs.tags
    local_tags = {
    Scope       = "alz-${var.deployment_shortnames[var.deployment_type]}"
  }
  env_tags= merge(local.tags,local.local_tags)

  cidr          = local.network_config.mgmt_vnet

  env_network_config = {
      cidr          = local.cidr
      snet_vm       = cidrsubnet(local.cidr, 2, 0) # /26
      snet_pe       = cidrsubnet(local.cidr, 2, 1) # /26
  }
}

# Subnet Configuration
locals {
  env_subnets = {
    for k, v in local.env_network_config :
    k => {
      cidr = v
      name = replace(k, "_", "-")  # transforms snet_appgw -> snet-appgw
    } if startswith(k, "snet_")
  }
}