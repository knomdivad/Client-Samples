# Configure the Azure provider
terraform {
  required_version = ">= 1.9, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.108.0"
    }
  }
  backend "azurerm" {
    subscription_id      = "00000000-0000-0000-0000-000000000000"
    resource_group_name  = "rg-comp-automation-shared-services"
    storage_account_name = "comp"
    container_name       = "terraform-state"
    key                  = "comp.pfw.tfstate"
  }
}

provider "azurerm" {
  features {}
  #  resource_provider_registrations = "extended"
  subscription_id = "00000000-0000-0000-0000-000000000000"
  tenant_id       = "00000000-0000-0000-0000-000000000000"
}