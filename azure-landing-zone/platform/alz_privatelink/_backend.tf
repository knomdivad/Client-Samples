terraform {
  backend "azurerm" {
    resource_group_name  = "rg-company-automation-shared-services"
    storage_account_name = "company"
    container_name       = "terraform-state"
    key                  = "alz/alz.pvtlink.tfstate"
    subscription_id      = "00000000-0000-0000-0000-000000000000"
    tenant_id            = "00000000-0000-0000-0000-000000000000"
  }
}

data "terraform_remote_state" "shared" {
  backend = "azurerm"
  config = {
    resource_group_name  = "rg-company-automation-shared-services"
    storage_account_name = "company"
    container_name       = "terraform-state"
    key                  = "alz/alz.common.tfstate"
    subscription_id      = "00000000-0000-0000-0000-000000000000"
    tenant_id            = "00000000-0000-0000-0000-000000000000"
  }
}

data "terraform_remote_state" "core" {
  backend = "azurerm"
  config = {
    resource_group_name  = "rg-company-automation-shared-services"
    storage_account_name = "company"
    container_name       = "terraform-state"
    key                  = "alz/alz.core.tfstate"
    subscription_id      = "00000000-0000-0000-0000-000000000000"
    tenant_id            = "00000000-0000-0000-0000-000000000000"
  }
}