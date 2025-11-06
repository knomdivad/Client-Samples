variable "deployment_backend" {
  description = "Deployment configurations"
  type = object({
    kv_rg           = string
    kv_name         = string
    secret_name     = string
    subscription_id = string
    prefix          = string
  })
  default = {
    kv_rg           = "rg-company-automation-shared-services"
    kv_name         = "kv-company-automation"
    secret_name     = "company-ps-config"
    subscription_id = "00000000-0000-0000-0000-000000000000"
    prefix          = "company-ps"
  }
}

variable "backend_config" {
  description = "Mapping for subscriptions to ALZ Modules"
  type        = map(any)
  default = {
    "core" = {
      name    = "core"
      alias   = "identity"
      path    = "alz_core"
      sub_key = "ident"
      backend = true
    },
    "mgmt" = {
      name    = "mgmt"
      alias   = "management"
      path    = "alz_management"
      sub_key = "mgmt"
      backend = true
    },
    "pvtlink" = {
      name    = "pvtlink"
      alias   = "conn"
      path    = "alz_privatelink"
      sub_key = "conn"
      backend = true
    },
    "vwan" = {
      name    = "vwan"
      alias   = "conn"
      path    = "alz_virtualwan"
      sub_key = "conn"
      backend = true
    },
    "vwan_ident" = {
      name    = "vwan_ident"
      alias   = "identity"
      path    = "alz_virtualwan"
      sub_key = "ident"
      backend = false
    },
    "bootstrap" = {
      name    = "bootstrap"
      alias   = "management"
      path    = "alz_bootstrap"
      sub_key = "mgmt"
      backend = true
    },
  }
}