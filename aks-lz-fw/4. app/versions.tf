## Setup the Terraform to create Azure resources and use Azure storage account to store the Terraform state file

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.98"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-infops-prd-cc"
    storage_account_name = "stcompinfopsf6k9"
    container_name       = "tfstate"
    key                  = "youthhub"
  }
}

provider "azurerm" {
  features {}
}

provider "azurerm" {
  features {}
  subscription_id = "xxxxx"
  alias           = "hub-conn"
}

provider "azurerm" {
  features {}
  subscription_id = "xxxxx"
  alias           = "abc"
}

provider "azurerm" {
  features {}
  subscription_id = "xxxxx"
  alias           = "def"
}