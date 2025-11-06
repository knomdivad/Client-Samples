include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  deployment          = values.deployment
  subscription_config = values.subscription_config
  cidr_offset         = values.cidr_offset
}