###########################################################
# Deployment
###########################################################
variable "deployment" {
  description = "Platform Deployment Configuration"
  type = object({
    app               = string
    env               = string
    architecture_name = string
    location          = string
    regions           = optional(list(string), ["eastus", "westus"])
    tenant_id         = string
  })
}

###########################################################
# Subscription Placement to Management Group Hierarchy
###########################################################
variable "subscription_placement" {
  description = "Subscription Placement to Management Group Hierarchy"
  type = map(object({
    subscription_id       = string
    management_group_name = string
   }))
}

###########################################################
# CIDR
###########################################################
variable "vnet_offset" {
  type = number
  default = 3
}

variable "snet_offset" {
  type = number
  default = 3
} 

variable "cidr_map" {
    type        = map(string)

  default = {
    "rez"              = "10.200.0.0/16"
    "alz"              = "10.200.0.0/23"
    "prd"              = "10.200.1.0/23"
    "stg"              = "10.200.2.0/23"
    "dev"              = "10.200.3.0/23"
  }
}

variable "dns_vnet_cidr" {
  type = list(string)
  default = []
}