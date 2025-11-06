include "root" {
  path   = find_in_parent_folders("root-platform.hcl")
}

inputs = {
  deployment_type   = values.deployment_type
  deployment_region = values.deployment_region
}