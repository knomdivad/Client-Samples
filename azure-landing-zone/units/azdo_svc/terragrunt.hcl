include "root" {
  path = find_in_parent_folders("root_azdo.hcl")
}

inputs = {
  deployment            = values.deployment
  azdo_config           = values.azdo_config
}