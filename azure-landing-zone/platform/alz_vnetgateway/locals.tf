# Locals
locals {
  deployment    = data.terraform_remote_state.shared.outputs.deployment
  environment   = data.terraform_remote_state.shared.outputs.environment
  tags          = data.terraform_remote_state.shared.outputs.tags
  env_name      = "${local.environment.env}-${var.deployment_shortnames[var.deployment_type]}-${local.environment.location_shortname}"

  network_cidr  = data.terraform_remote_state.shared.outputs.network_cidr

  vnetgw_cidr   =  local.network_cidr.vwan_hub

  local_tags = {
    Scope       = "alz-${var.deployment_shortnames[var.deployment_type]}"
  }
  env_tags= merge(local.tags,local.local_tags)
}

# Environment Locals
locals {
  resource_group_name = "rg-${local.env_name}"
  vnetgw_name         = "vnetgw-${local.env_name}"
}