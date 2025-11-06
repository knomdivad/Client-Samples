# Azure Landing Zone Deployment Process

## Pre-Requisites

* Command Line Options

    * PowerShell v7 (Core)
    * WSL

| Requirement   | Install       |
| ------------- | ------------- |
| `az cli`      | `winget install --exact --id Microsoft.AzureCLI` |
| `Terraform`   | `winget install --id=Hashicorp.Terraform  -e` |

### Resources
* Azure Resources for Deployment
    * Keyvault for Storing Configuration Secrets
    * Storage Account for Terraform State File

## Deployment Order

### Pre-Requisite Resources
----
#### Subscriptions Created for Platform Landing Zone

  | Subscription | Example |
  |--------------|---------|
  | Managment    | sub-mgmt-customer-prd  |
  | Identity     | sub-ident-customer-prd |
  | Connectivity | sub-conn-customer-prd  |


#### Tenant Access / EntraID Access
* Access to EntraID for Service principal creation
    * Global Admin
* Service Principal
    * Managment Group Contributor - Tenant Level
    * TBD

### Access Configuration
---
1. Create Service Principal
    * Permissions Required
        * Management Group Contributor
        * Global Admin ? - TBD
2. Configure Secrets in Azure Keyvault
    * PowerShell Process --> link tbd
    * Ansible Process --> link tbd
3. Deployment Preperation
    * Decide Prefix
    * Managment group Hiearchy Design
    * Networking Options
    * CIDR Ranges Defined from /16
4. Deploy `alz_backend`
   Backend Configuration reads the secrets created from Step 2 to create `backend` and `provider` configurations in each `alz` module

    ```
      deployment_backend = {
        kv_rg           = "rg-company-automation-shared-services"
        kv_name         = "kv-company-automation"
        secret_name     = "company-ps-config"
        subscription_id = "00000000-0000-0000-0000-000000000000"
        prefix          = "company-ps"
        }

        backend_config = {
        "core" = {
                name    = "core"
                alias   = "identity"
                path    = "alz_core"
                sub_key = "ident"
            },
        "mgmt" = {
                name    = "mgmt"
                alias   = "management"
                path    = "alz_management"
                sub_key = "mgmt"
            },
        "vwan" = {
                name    = "vwan"
                alias   = "conn"
                path    = "alz_virtualwan"
                sub_key = "conn"
            },
        "pvtlink" = {
                name    = "pvtlink"
                alias   = "conn"
                path    = "alz_privatelink"
                sub_key = "conn"
            },
        }
    ```
### Terraform Configuration
1. Create `tfvars` file for `alz_common`

    ```
    deployment = {
        prefix            = "company-ps"
        architecture_name = "company-ps"
        name              = "Company"
        location          = "eastus"
        env               = "ALZ"
        tenant_id         = "value"
        deploy_vwan       = true
        deploy_vnetgw     = false
        deploy_er         = false
        deploy_pldns      = true
        }

        cidr_offset = 4

        cidr_map = {
          "ALZ" = "10.207.0.0/16"
        }

        subscription_placement = {
        "company-ps-management" = {
            subscription_id       = "10090082-af41-4e36-96ab-02781fddb655"
            management_group_name = "company-ps-management"
        }
        "company-ps-identity" = {
            subscription_id       = "01aefa56-8c01-4e69-bf3c-bf34148322fa"
            management_group_name = "company-ps-identity"
        }
        "company-ps-connect" = {
            subscription_id       = "e007f390-9eb5-4bcd-8817-c939f0a8d4e7"
            management_group_name = "company-ps-connectivity"
        }
        "company-sandbox" = {
            subscription_id       = "6b162aed-3477-47a2-b1f2-4fcf8d4f8009"
            management_group_name = "company-ps-sandbox"
        }
        "company-automation" = {
            subscription_id       = "00000000-0000-0000-0000-000000000000"
            management_group_name = "company-ps-corp"
        }
    }
 
2. Create Managment Group Hierachry in `/lib`
    * FileName : `<custom-prefix>.alzarchitecture_definition.yaml`
    * [Schema reference](https://github.com/Azure/Azure-Landing-Zones-Library/tree/main/schemas)
    * Example customer Schemas in `/docs/definitions`

3. Apply Shared Configuration - `alz_common`
## ALZ Deployment Module Order Overview

    Preparation
    ===========
    alz_backend     : backend and provider configurations
    alz_common      : Create Common deployment Variables
    
    Landing Zones
    =============
    alz_management  : Management
    alz_core        : Identity
    alz_privatelink : PrivateLink

    alz_virtualwan  OR alz_hubnetworking

```mermaid
flowchart TD
  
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