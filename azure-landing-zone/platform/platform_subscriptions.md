# Platform Configuration

```
tenantid : 00000000-0000-0000-0000-000000000000
conn     : 91d97a43-2ca0-41d0-bad7-b37496e9a21d
ident    : 3cb716a4-1360-4b44-a33e-6d2903bfebe4
mgmt     : a7bcaf9a-231f-41c2-a9c4-ed945958ff5a
```

```
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-company-automation-shared-services"
    storage_account_name = "company"
    container_name       = "terraform-state"
    key                  = "alz/alz.common.tfstate"
    subscription_id      = "00000000-0000-0000-0000-000000000000"
    tenant_id            = "00000000-0000-0000-0000-000000000000"
  }
}
```