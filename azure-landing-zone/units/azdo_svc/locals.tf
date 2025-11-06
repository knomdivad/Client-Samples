###########################################################
# Tags
###########################################################

###########################################################
# Locals
###########################################################
locals {
  location_shortname = var.location_map[var.deployment.location]
  app                = var.deployment.app
  env                = var.deployment.environment
  wlz                = var.deployment.wlz
  
  env_name           = "${local.env}-${local.app}-${local.location_shortname}"
}