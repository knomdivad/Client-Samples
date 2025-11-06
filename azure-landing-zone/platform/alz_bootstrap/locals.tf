################################################
# Locals
################################################

locals {
  location_shortname  = var.location_map[var.deployment.location]
  env                 = var.deployment.env
  env_name            = "${local.location_shortname}-${local.env}"

  default_tags={
    BuildBy     = "Company"
    ManagedBy   = "Terraform"
    BuildDate   = replace(substr(timestamp(), 0, 10), "-", "")
  }

  local_tags = {
    Scope       = "alz-bootstrap"
    Description = "Resource Pre-requisites for ALZ Deployment"
  }

  env_tags= merge(local.default_tags,local.local_tags)
}