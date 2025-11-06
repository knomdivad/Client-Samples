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

  ident_cidr    = local.network_config.ident_vnet

  mgmt_log_analytics_workspace_id = data.terraform_remote_state.mgmt.outputs.log_analytics_workspace.id
}