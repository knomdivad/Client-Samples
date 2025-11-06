###########################################################
# Tags
###########################################################
locals{
  default_tags={
    BuildBy      = "Company"
    ManagedBy    = "Terraform"
    BuildDate    = replace(substr(timestamp(), 0, 10), "-", "")
    Application  = "Azure Landing Zone"
    BusinessUnit = "InfraOps"
    Compliance   = "None"
    CostCenter   = "None"
    Environment  = var.deployment.env
    Project      = "None"
    ServiceLevel = "None"
  }
}

###########################################################
# Env Vars - Production
###########################################################
locals {
  location_shortname  = var.location_map[var.deployment.location]
  app                 = var.deployment.app
  env                 = var.deployment.env
  env_name            = "${local.env}-${local.app}"
}

locals{
  env_config = {
    for loc in var.deployment.regions :
    loc => {
      location_shortname = var.location_map[loc]
      alz_cidr           = var.cidr_map["${var.deployment.env}-${var.deployment.app}-${var.location_map[loc]}"]
      env                = local.env
      env_name           = local.env_name
    }
  }

  network_config = {
    for loc in var.deployment.regions :
    loc => {
      alz_cidr   = var.cidr_map["${var.deployment.env}-${var.deployment.app}-${local.env_config[loc].location_shortname}"]
      vwan_hub   = cidrsubnet(var.cidr_map["${var.deployment.env}-${var.deployment.app}-${local.env_config[loc].location_shortname}"], var.snet_offset,0)
      mgmt_vnet  = cidrsubnet(var.cidr_map["${var.deployment.env}-${var.deployment.app}-${local.env_config[loc].location_shortname}"], var.snet_offset,1)
      ident_vnet = cidrsubnet(var.cidr_map["${var.deployment.env}-${var.deployment.app}-${local.env_config[loc].location_shortname}"], var.snet_offset,2)
      vwan_vnet  = cidrsubnet(var.cidr_map["${var.deployment.env}-${var.deployment.app}-${local.env_config[loc].location_shortname}"], var.snet_offset,3)
      dns_vnet   = var.dns_vnet_cidr
    }
  }
} 