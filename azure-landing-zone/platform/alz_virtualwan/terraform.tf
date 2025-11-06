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

# provider "azapi" {
#   # AzAPI is used by AVM modules for advanced Azure API interactions
# }

# data "azapi_client_config" "current" {}