locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  # Deployment
  env       = local.env_vars.locals.env
  app       = local.env_vars.locals.app
  wlz       = local.env_vars.locals.wlz
  location  = local.env_vars.locals.location
  sub_env   = local.env_vars.locals.sub_env
  sub_vwan  = "91d97a43-2ca0-41d0-bad7-b37496e9a21d"

  # State Configuration
  sub_state  = "00000000-0000-0000-0000-000000000000"
  rg_state   = "rg-company-automation-shared-services"
  rg_stacct  = "company"
  container  = "terraform-state"
  shared_key = "alz/alz.common.tfstate"

  tenant_id  = "00000000-0000-0000-0000-000000000000"
}
generate "backend" {
  path      = "_tg_backend.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
  terraform {
    backend "azurerm" {
      resource_group_name  = "${local.rg_state}"
      storage_account_name = "${local.rg_stacct}"
      container_name       = "${local.container}"
      key                  = "wlz/${local.env}-${local.location}-${local.app}.tfstate"
      subscription_id      = "${local.sub_state}"
      tenant_id            = "${local.tenant_id}"
    }
  }
  
  data "terraform_remote_state" "shared" {
    backend = "azurerm"
    config = {
      resource_group_name  = "${local.rg_state}"
      storage_account_name = "${local.rg_stacct}"
      container_name       = "${local.container}"
      key                  = "${local.shared_key}"
      subscription_id      = "${local.sub_state}"
      tenant_id            = "${local.tenant_id}"
     }
    }
EOF
}

generate "provider" {
  path      = "_tg_providers.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "azurerm" {
  features {}
  alias = "env"
  resource_provider_registrations = "all"
  subscription_id      = "${local.sub_env}"
  tenant_id            = "${local.tenant_id}"
}

provider "azurerm" {
  features {}
  alias = "vwan"
  resource_provider_registrations = "all"
  subscription_id      = "${local.sub_vwan}"
  tenant_id            = "${local.tenant_id}"
}
EOF
}


# ---------------------------------------------------------------------------------------------------------------------
# GLOBAL PARAMETERS
# These variables apply to all configurations in this subfolder. These are automatically merged into the child
# `terragrunt.hcl` config via the include block.
# ---------------------------------------------------------------------------------------------------------------------

# Configure root level variables that all resources can inherit. This is especially helpful with multi-account configs
# where terraform_remote_state data sources are placed directly into the modules.

# inputs = merge(
#   local.account_vars.locals,
#   local.region_vars.locals,
# )
