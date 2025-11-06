terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.107.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-infops-prd-cc"
    storage_account_name = "stcompinfopsf6k9"
    container_name       = "tfstate"
    key                  = "lz.connectivity"
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id_connectivity
  skip_provider_registration = true
}