provider "azurerm" {
  features {}
  resource_provider_registrations = "extended"
  alias                = "management"
  subscription_id      = "a7bcaf9a-231f-41c2-a9c4-ed945958ff5a"
  tenant_id            = "00000000-0000-0000-0000-000000000000"
}

provider "azapi" {
  subscription_id      = "a7bcaf9a-231f-41c2-a9c4-ed945958ff5a"
  tenant_id            = "00000000-0000-0000-0000-000000000000"
}