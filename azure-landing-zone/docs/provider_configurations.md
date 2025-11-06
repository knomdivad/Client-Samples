# Provider Registrations in Terraform

https://github.com/hashicorp/terraform-provider-azurerm/blob/main/internal/resourceproviders/required.go

https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/4.0-upgrade-guide

```bash

provider "azurerm" {
    features {}
    resource_provider_registrations = "core"
    resource_providers_to_register = [
        "Microsoft.ManagedIdentity",
        "Microsoft.Network",
        "Microsoft.OperationalInsights",
        "Microsoft.Automation",
        "Microsoft.Storage",
    ]
    alias = "conn"
    subscription_id = "cdb925f7-cb39-462f-b68e-9c85aa065c74"
    tenant_id       = "b36a1e05-4a62-442b-83cf-dbdd6d7810e4"
}

```


# Common Providers
```
    Microsoft.RecoveryServices
    Microsoft.OperationalInsights
    Microsoft.RecoveryServices
    Microsoft.Network
```