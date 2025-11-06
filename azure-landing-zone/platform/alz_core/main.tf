# Override libary to provide custom definitions
provider "alz" {
  library_references = [
    {
      path = "platform/alz"
      ref  = "2025.02.0"
    },
    {
      custom_url = "../../lib"
    }
  ]
}

# https://registry.terraform.io/modules/Azure/avm-ptn-alz/azurerm/latest
module "alz_core" {
  count   = var.deploy_platform_configuration ? 1 : 0 # Only deployed in primary

  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.13.0"
  enable_telemetry = false
  providers = {
    azurerm = azurerm.identity
  }
  architecture_name      = local.deployment.architecture_name
  location               = local.deployment.location
  parent_resource_id     = local.deployment.tenant_id
  subscription_placement = local.sub_placement

  policy_assignments_to_modify = {
    "mg-alz-conn" = {
      policy_assignments = {
        Enable-DDoS-VNET = {
          enforcement_mode = "DoNotEnforce"
        }
      }
    }
    "mg-alz-ident" = {
      policy_assignments = {
        Deny-Subnet-Without-Nsg = {
          enforcement_mode = "DoNotEnforce"
        }
      }
    }
    "mg-workloads" = {
      policy_assignments = {
        Enable-DDoS-VNET = {
          enforcement_mode = "DoNotEnforce"
        }
        Deny-Subnet-Without-Nsg = {
          enforcement_mode = "DoNotEnforce"
        }
      }
    }
    "mg-alz-root" = {
      policy_assignments = {
        Deploy-AzActivity-Log = {
          parameters = {
            logAnalytics = jsonencode({
              value = local.mgmt_log_analytics_workspace_id
            })
          }
        }
        Deploy-Diag-LogsCat = {
          parameters = {
            logAnalytics = jsonencode({
              value = local.mgmt_log_analytics_workspace_id
            })
          }
        }
        # Enforce-DNS-Servers = {
        #   enforcement_mode = "DoNotEnforce"
        #   parameters = {
        #     dnsServers = jsonencode({ value = var.dns_servers })
        #   }
        #}
        Inherit-RG-Tags = {
          enforcement_mode = "Default"
          parameters = {
            Environment  = jsonencode({ value = var.tag_enforce[0] })
            CostCenter   = jsonencode({ value = var.tag_enforce[1] })
            Project      = jsonencode({ value = var.tag_enforce[2] })
            Application  = jsonencode({ value = var.tag_enforce[3] })
            Compliance   = jsonencode({ value = var.tag_enforce[4] })
            BusinessUnit = jsonencode({ value = var.tag_enforce[5] })
            ServiceLevel = jsonencode({ value = var.tag_enforce[6] })
          }
        }
      }
    }
  }
  retries = {
    management_groups = {
      error_message_regex = [
        "AuthorizationFailed",
        "Failed to retrieve resource",
      ]
      interval_seconds     = 10
      max_interval_seconds = 180
      multiplier           = 1.5
      randomization_factor = 0.5
    }
  }
  timeouts = {
    management_group = {
      create = "20m"
      delete = "20m"
      read   = "20m"
      update = "20m"
    }
  }
}