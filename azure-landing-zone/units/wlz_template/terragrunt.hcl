include "root" {
  path   = find_in_parent_folders("root.hcl")
}

inputs = {
  deployment            = values.deployment
  snet_config           = values.snet_config
  snet_offset           = values.snet_offset
}