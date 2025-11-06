provider "azurerm" {
  features {}
  resource_provider_registrations = "extended"
  alias                = "conn"
  subscription_id      = "91d97a43-2ca0-41d0-bad7-b37496e9a21d"
  tenant_id            = "00000000-0000-0000-0000-000000000000"
}

provider "azapi" {
  subscription_id      = "91d97a43-2ca0-41d0-bad7-b37496e9a21d"
  tenant_id            = "00000000-0000-0000-0000-000000000000"
}