locals {
  env                   = "sbx"
  app                   = "net"
  location              = "centralus"
}

unit "wlz_networking" {
  source = "${get_repo_root()}/units//wlz_template"
  path   = "net-stack"

  values = {
    deployment = {
      env                = "sbx"
      app                = "net"
      wlz                = "net"
      location           = "centralus"
      deploy_storage     = false
      deploy_appinsights = false
      deploy_sqlmi       = false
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
      snet_fw = {
        name        = "snet-fw"
        snet        = "subnet_24_1"
        netnum      = 2
        delegations = ""
        actions     = []
        default_nsg = true
      }
    }
  }

  no_dot_terragrunt_stack = true
}