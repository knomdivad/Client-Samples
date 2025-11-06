# Get the connectivity and management configuration settings

data "terraform_remote_state" "connectivity" {
  backend = "azurerm"
  config = {
    resource_group_name  = "rg-infops-prd-cc"
    storage_account_name = "stcompinfopsf6k9"
    container_name       = "tfstate"
    key                  = "lz.connectivity"
  }
}

data "terraform_remote_state" "management" {
  backend = "azurerm"
  config = {
    resource_group_name  = "rg-infops-prd-cc"
    storage_account_name = "stcompinfopsf6k9"
    container_name       = "tfstate"
    key                  = "lz.management"
  }
}
