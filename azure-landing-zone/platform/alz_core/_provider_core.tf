provider "azurerm" {
  features {}
  resource_provider_registrations = "extended"
  alias                = "identity"
  subscription_id      = "3cb716a4-1360-4b44-a33e-6d2903bfebe4"
  tenant_id            = "00000000-0000-0000-0000-000000000000"
}

provider "azapi" {
  subscription_id      = "3cb716a4-1360-4b44-a33e-6d2903bfebe4"
  tenant_id            = "00000000-0000-0000-0000-000000000000"
}