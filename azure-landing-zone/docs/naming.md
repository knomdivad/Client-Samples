# Naming Conventions
Naming Seeds
  * `<env>` : `prd/stg/dev`
  * `<function>` : What the purpose is (also reffered to as the "Workload" or `wlz`)
  * `<region>` : Region shortname (`East US` == `eus`)
  * `<application>` : Used in resources within subscriptions for distingusing child purpose

## Subscription
    Pattern:
    <env>-<function | workload>-sub
    
    Examples:
      prd-alz-mgmt-sub
      prd-alz-ident-sub

      prd-lab-sub
      dev-lab-sub
     
      sbx-poc-sub
      sbx-networking-sub

## Resource Group
    Pattern:
    <env>-<function> | <application>-<region>

    Examples:
      dev-lab-conn-cus-rg
      dev-lab-mgmt-cus-rg
      prd-lab-appname-cus-rg

## Resources
### Pattern : `<env>-<wlz>-<region>-<type>`


### Log Analytics Workspace

```
  Pattern:
  <env>-<wlz>-<region>-<type>
  
  Example:
  dev-lab-cus-law
```

### Networking
```
Virtual Network:
  prd-lab-cus-vnet
  sbx-net-wus-vent

Subnets:
  Pattern: <env>-<wlz>-snet-<function>
  prd-lab-snet-vm
  dev-poc-snet-db

```

### Storage Accounts
```
<env><function>stor<region>

  Example:
  prdoperationosstoreus

```
*Note*: Due to the global uniqueness of storage accounts and limiting naming allowances, its recommended to try and share a storage account when possible from a central shared `mgmt` context in the `alz`

### KeyVault
```
dev-lab-management-cus-kv
dev-app-openshift-cus-kv
```

### Virtual Machine
```
dev-lab-openshift-cus-01
```

---

# Azure Resource Prefixes

This guide provides a list of recommended prefixes for Azure resources, aligned with Microsoft naming conventions. These prefixes help maintain clear, consistent, and scalable naming across environments.

> ✅ Tip: Combine these prefixes with environment codes (e.g., `dev`, `prod`, `test`) and region codes (`eus`, `wus`, etc.) for fully qualified names.

---

## 📦 Common Resource Type Prefixes

| Resource Type                 | Prefix   | Example Name                  |
|-------------------------------|----------|-------------------------------|
| Resource Group                | `rg`     | `rg-prod-app1-eus`            |
| Virtual Network               | `vnet`   | `vnet-core-eus`               |
| Subnet                        | `snet`   | `snet-web-eus`                |
| Network Security Group        | `nsg`    | `nsg-app1-web-eus`            |
| Route Table                   | `rt`     | `rt-hub-eus`                  |
| Public IP Address             | `pip`    | `pip-bastion-eus`             |
| Load Balancer                 | `lb`     | `lb-internal-app1-eus`        |
| Application Gateway           | `agw`    | `agw-prod-app1-eus`           |
| Application Security Group    | `asg`    | `asg-web-eus`                 |
| Bastion Host                  | `bast`   | `bast-core-eus`               |
| Network Interface             | `nic`    | `nic-web-01`                  |

---

## 🧮 Compute Resources

| Resource Type                  | Prefix   | Example Name                  |
|--------------------------------|----------|-------------------------------|
| Virtual Machine                | `vm`     | `vm-web-01`                   |
| Virtual Machine Scale Set      | `vmss`   | `vmss-api-prod`               |
| Availability Set               | `avail`  | `avail-db-prod`               |
| Disk                           | `disk`   | `disk-web-01`                 |
| Image                          | `img`    | `img-base-win2019`            |

---

## ☁️ App & Data Services

| Resource Type                  | Prefix   | Example Name                  |
|--------------------------------|----------|-------------------------------|
| App Service Plan               | `asp`    | `asp-webapps-prod`            |
| App Service / Web App          | `app`    | `app-api-prod`                |
| Function App                   | `func`   | `func-data-ingest`            |
| Logic App                      | `logic`  | `logic-order-process`         |
| Storage Account                | `st`     | `stapp1prod001`               |
| Key Vault                      | `kv`     | `kv-app1-prod`                |
| SQL Server                     | `sql`    | `sql-app1-prod`               |
| SQL Database                   | `sqldb`  | `sqldb-app1-prod`             |
| Cosmos DB Account              | `cosmos` | `cosmos-app1-prod`            |
| Redis Cache                    | `redis`  | `redis-app1-prod`             |
| Application Insights           | `appi`   | `appi-app1-prod`              |

---

## 🔐 Identity & Security

| Resource Type                  | Prefix   | Example Name                  |
|--------------------------------|----------|-------------------------------|
| Managed Identity               | `id`     | `id-app1-prod`                |
| Role Assignment                | `ra`     | `ra-kv-access`                |
| Azure AD Application           | `aadapp` | `aadapp-app1`                 |

---

## 🌐 Networking (Advanced)

| Resource Type                  | Prefix   | Example Name                  |
|--------------------------------|----------|-------------------------------|
| VPN Gateway                    | `vpngw`  | `vpngw-hub-eus`               |
| ExpressRoute Gateway           | `ergw`   | `ergw-core`                   |
| Virtual WAN                    | `vwan`   | `vwan-global`                 |
| Virtual Hub                    | `vhub`   | `vhub-westus`                 |
| Firewall                       | `azfw`   | `azfw-hub-eus`                |
| Private Endpoint               | `pep`    | `pep-kv-eus`                  |
| Private DNS Zone               | `pdns`   | `pdns-privatelink-blob-core`  |

---

## 🧪 Environments and Regions

| Type             | Convention   | Example         |
|------------------|--------------|------------------|
| Environment Code | `dev`, `test`, `prod`, `qa` | `vm-app1-prod` |
| Region Code      | `eus`, `wus2`, `uks`, `jpe` | `st-app1-eus`  |

---

## 🧭 Naming Format Suggestion



## 📚 Resources

- [Microsoft Azure Naming Tool](https://aka.ms/AzNamingTool)
- [Microsoft Cloud Adoption Framework - Naming Convention](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)