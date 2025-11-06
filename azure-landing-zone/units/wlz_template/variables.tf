###########################################################
# Deployment
###########################################################
variable "deployment" {
  description = "Deployment configurations"
  type = object({
    env                = string
    app                = string
    wlz                = string
    location           = optional(string, "eastus")
    deploy_storage     = optional(bool, false)
    deploy_appinsights = optional(bool, false)
    deploy_sqlmi       = optional(bool, false)
    deploy_acr         = optional(bool, false)
    deploy_rsv         = optional(bool, false)
    deploy_kv          = optional(bool, false)
  })
}

variable "tenant_id" {
  description = "Tenant ID for the Azure AD"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "kv_config" {
  description = "Key Vault configuration"
  type = object({
    enabled_for_deployment          = optional(bool, true )
    enabled_for_disk_encryption     = optional(bool, true )
    enabled_for_template_deployment = optional(bool, true )
  })

  default = {
    enabled_for_deployment          = true
    enabled_for_disk_encryption     = true
    enabled_for_template_deployment = true
  }

}

variable "storage_config" {
  description = "Storage Account configuration"
  type = object({
    enable_https_traffic_only     = optional(bool, true)
    min_tls_version               = optional(string, "TLS1_2")
    public_network_access_enabled = optional(bool, false)
  })

  default = {
    enable_https_traffic_only     = true
    min_tls_version               = "TLS1_2"
    public_network_access_enabled = false
  }
}

###########################################################
# Network Configurations
###########################################################
variable "snet_config" {
  description = "Network configurations for subnets"
  type = map(object({
    name        = string
    snet        = string
    netnum      = number
    delegations = optional(string, "")
    actions     = optional(list(string), [])
    default_nsg = optional(bool, true)
  }))

  default = {
    snet_vm = {
      name        = "snet-default"
      snet        = "subnet_24_1" #For /24 subnet
      netnum      = -1 #For /24 subnet must == -1
      delegations = ""
      actions     = []
      default_nsg = true
    }
    snet_pe = {
      name        = "snet-pe"
      snet        = "subnet_24_2" #For /26 subnet
      netnum      = 0
      delegations = ""
      actions     = []
      default_nsg = true
    }
  }
}

###########################################################
# CIDR Offset
###########################################################
variable "cidr_offset" {
  description = "Offset for VNET CIDR calculations"
  type        = number
  default     = 2 # /24
}

variable "snet_offset" {
  description = "Offset for SNET CIDR calculations"
  type        = number
  default     = 2 # /26
}

# List of Azure regions for ACR geo-replication
# variable "acr_replica_locations" {
#   description = "Optional list of Azure regions for ACR geo-replication. Example: ['westus2', 'northeurope']"
#   type        = list(string)
#   default     = []
# }

variable "next_hop" {
  type = map(object({
    fw_vip  = string
  }))
  default = {
    cus = {
      
      fw_vip  = "10.207.253.38"
    }
    wus = {
      fw_vip  = "10.208.253.38"
    }
  }
}