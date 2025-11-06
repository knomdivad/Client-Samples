##############################################################################
# Shared Variables for All ALZ# Fetch remote state from the shared module
##############################################################################
locals {
  deployment         = data.terraform_remote_state.shared.outputs.deployment
  ptn_config         = data.terraform_remote_state.shared.outputs.env_config
  env_config         = data.terraform_remote_state.shared.outputs.env_config[var.deployment_region]
  network_config     = data.terraform_remote_state.shared.outputs.network_config[var.deployment_region]
  ptn_network_config = data.terraform_remote_state.shared.outputs.network_config

  app                = local.deployment.app
  env_name           = local.env_config.env_name
  location_name      = local.env_config.location_shortname
  deployment_name    = var.deployment_shortnames[var.deployment_type]

  env                = "${local.deployment.app}-${local.location_name}-${local.deployment_name}"

  tags               = data.terraform_remote_state.shared.outputs.tags
  local_tags         = {
    Scope       = "alz-${var.deployment_shortnames[var.deployment_type]}"
  }
  env_tags           = merge(local.tags, local.local_tags)
}
##############################################################################
# Global Scope
##############################################################################
locals {
   resource_group_name = "rg-${local.env}"
   virtual_wan_name    = "vwan-${local.env_name}"

   vnet_cidr           = local.network_config.vwan_vnet
}
##############################################################################
# Regional Deployments
##############################################################################
locals {
  vwan_config ={
    for region in local.deployment.regions :
    region => {
        vwan_cidr            = local.ptn_network_config[region].vwan_hub
        vnet_cidr            = local.ptn_network_config[region].vwan_vnet
        
        virtual_hub_key      = "${local.env_name}-vhub-${local.ptn_config[region].location_shortname}"
        virtual_hub_name     = "${local.env_name}-vhub-${local.ptn_config[region].location_shortname}"
        
        vpn_gateways_key     = "${local.env_name}-vhub-vpn-gw-${local.ptn_config[region].location_shortname}"
        vpn_gateways_name    = "${local.env_name}-vhub-vpn-gw-${local.ptn_config[region].location_shortname}"

        er_gateway_key       = "${local.env_name}-egw-${local.ptn_config[region].location_shortname}"
        er_gateway_name      = "${local.env_name}-eg-${local.ptn_config[region].location_shortname}"
        vpn_config = {
          site_name = "${local.env_name}-vhub-${local.ptn_config[region].location_shortname}"
          link_name = "vpn-link-${index(local.deployment.regions, region) + 1}"
        }
    }

  }
}