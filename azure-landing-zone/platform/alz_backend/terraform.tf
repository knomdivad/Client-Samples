# Configure the Azure provider
terraform {
  required_version = ">= 1.9, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.108.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.deployment_backend.subscription_id
}