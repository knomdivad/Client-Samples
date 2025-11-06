terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.98.0"
    }

  }

  backend "azurerm" {
    subscription_id      = "xxxxx"
    resource_group_name  = "rg-infops-prd-cc"
    storage_account_name = "stcompinfopsf6k9"
    container_name       = "tfstate"
    key                  = "asa.tfstate"
  }

}

provider "azurerm" {
  features {}
  subscription_id = "xxxxx"
  tenant_id       = "ddddd"

}