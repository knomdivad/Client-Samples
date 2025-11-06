# Azure Landing Zone AVM
Azure Landing Zone deployment with Azure Verified Modules

# References

## Azure Landing Zones Library
https://azure.github.io/Azure-Landing-Zones-Library/

https://github.com/Azure/Azure-Landing-Zones-Library

## ALZ Modules
https://azure.github.io/Azure-Landing-Zones/terraform/

* [ALZ core](https://registry.terraform.io/modules/Azure/avm-ptn-alz/azurerm/latest)
* [ALZ management](https://registry.terraform.io/modules/Azure/avm-ptn-alz-management/azurerm/latest)
* [Hub networking](https://registry.terraform.io/modules/Azure/avm-ptn-hubnetworking/azurerm/latest)
* [Virtual network gateway](https://registry.terraform.io/modules/Azure/avm-ptn-vnetgateway/azurerm/latest)
* [Virtual WAN](https://registry.terraform.io/modules/Azure/avm-ptn-virtualwan/azurerm/latest)
* [Private link DNS zones](https://registry.terraform.io/modules/Azure/avm-ptn-network-private-link-private-dns-zones/azurerm/latest)

## Platform ALZ
* https://github.com/Azure/Azure-Landing-Zones-Library/tree/main/platform/alz

# Build Process
* https://azure.github.io/Azure-Landing-Zones/terraform/gettingStarted/


## Requirements

* [Create Azure Service Principal](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/service_principal_client_secret)

## Architecture `alz`
[Archetype Definitions](https://github.com/Azure/Azure-Landing-Zones-Library/tree/main/platform/alz/archetype_definitions)
___
This hierarchy will be deployed as a child of the user-supplied root management group.
  

```mermaid
flowchart TD
  alz["Azure Landing Zones
     (root)"]
  landingzones["Workloads
(landing_zones)"]
  landingzones --> corp
  corp["Corp
(corp)"]
  landingzones --> online
  online["Workload (N)
(online)"]
  alz --> platform
  platform["Platform
(platform)"]
  platform --> connectivity
  connectivity["Connectivity
(connectivity)"]
  platform --> identity
  identity["Identity
(identity)"]
  platform --> management
  management["Management
(management)"]
  alz --> sandbox
  sandbox["Sandbox
(sandbox)"]

  alz --> decommissioned
  decommissioned["Decommissioned
(decommissioned)"]
  alz --> landingzones

```

## Module Deployment Order
[Deployment Process](/docs/deployment.md)
```mermaid
flowchart LR
  
  core["Identity
  (Core)"]
  mgmt["Management"]
  vwan["Virtual WAN"]
  hub["Hub Networking"]
  vgw["VNET Gateway"]
  pvt["Private Link DNS"]
  
mgmt-->core
core-->vwan-->pvt
core-->hub-->vgw-->pvt

```