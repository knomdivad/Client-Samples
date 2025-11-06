terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.30.0"
    }
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "~> 0.9.0"
    }
  }
}