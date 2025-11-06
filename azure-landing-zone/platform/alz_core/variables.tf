variable "deploy_platform_configuration" {
  description = "Enable or disable platform configuration deployment - Should only be deployed in primary region"
  type        = bool
  default     = false
}

variable "deployment_type" {
  description = "The type of deployment (must be one of: management, identity, connectivity, workload)"
  type        = string

  validation {
    condition     = contains(["management", "identity", "connectivity", "workload","privatelink","virtualwan","vnetgateway","vnethub"], var.deployment_type)
    error_message = "Invalid deployment type. Allowed values: management, identity, connectivity, workload."
  }
}

variable "deployment_shortnames" {
  description = "Mapping of deployment types to their short names"
  type        = map(string)

  default = {
    management   = "mgmt"
    identity     = "ident"
    connectivity = "conn"
    workload     = "wrkld"
    privatelink  = "pvtlink"
    virtualwan   = "vwan"
    vnetgateway  = "vnetgw"
    vnethub      = "vnethub"
  }
}

variable "deployment_region" {
  description = "The region where the deployment is located"
  type        = string
  default     = "eastus"
}

variable "tag_enforce" {
  type    = list(string)
  default = [""]
}

variable "dns_servers" {
  description = "List of DNS servers to enforce in the workload management group"
  type    = list(string)
  default = [""]
}