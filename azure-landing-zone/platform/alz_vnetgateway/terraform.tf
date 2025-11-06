# Configure the Azure provider
terraform {
  required_version = ">= 1.9, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.108.0"
    }
    alz = {
      source  = "azure/alz"
      version = "~> 0.16"
    }
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.0, >= 2.0.1"
    }
  }
}


provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  alias = "conn"
  subscription_id = "e007f390-9eb5-4bcd-8817-c939f0a8d4e7"
  tenant_id = "00000000-0000-0000-0000-000000000000"
}

# provider "azapi" {
#   # AzAPI is used by AVM modules for advanced Azure API interactions
# }

# data "azapi_client_config" "current" {}