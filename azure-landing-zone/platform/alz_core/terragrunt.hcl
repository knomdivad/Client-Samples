include "root" {
  path   = find_in_parent_folders("root-platform.hcl")
}

inputs = {
  deployment_region = values.deployment_region
  deploy_platform_configuration = values.deploy_platform_configuration
}