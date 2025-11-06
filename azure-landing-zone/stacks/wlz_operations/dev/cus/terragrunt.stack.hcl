locals {
  env                   = "dev"
  app                   = "operations"
  wlz                   = "ops"
  location              = "centralus"
}

unit "wlz_networking" {
  source = "${get_repo_root()}/units//wlz_template"
  path   = "ops-stack"

  values = {
    deployment = {
      env                = local.env
      app                = local.app
      wlz                = local.wlz
      location           = local.location
      deploy_storage     = true
      deploy_appinsights = false
      deploy_acr         = false
      deploy_rsv         = false
      deploy_sqlmi       = false
      deploy_kv          = true
    }
    
    snet_offset = 2 #/26
    
    snet_config = {
      snet_pe = {
        name        = "snet-pe"
        snet        = "subnet_24_1"
        netnum      = 0
        delegations = ""
        actions     = [""]
        default_nsg = true
      }
      snet_vm = {
        name        = "snet-vm"
        snet        = "subnet_24_1"
        netnum      = 1
        delegations = ""
        actions     = []
        default_nsg = true
      }
      snet_azdo = {
        name        = "snet-azdo"
        snet        = "subnet_24_1"
        netnum      = 2
        delegations = "Microsoft.ContainerInstance/containerGroups"
        actions     = []
        default_nsg = true
      }
    }
  }

  no_dot_terragrunt_stack = true
}

