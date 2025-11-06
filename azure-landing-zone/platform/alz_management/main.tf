resource "random_id" "id" {
  byte_length = 4
}

resource "azurerm_resource_group" "management" {
  provider = azurerm.management
  location = local.deployment.location
  name     = "rg-${local.env}"
}

resource "azurerm_automation_account" "aa" {
  provider = azurerm.management
  name                = "aa-${local.env}"
  location            = local.deployment.location
  resource_group_name = azurerm_resource_group.management.name
  sku_name            = "Basic"
}

resource "azurerm_user_assigned_identity" "management" {
  provider = azurerm.management
  location            = azurerm_resource_group.management.location
  name                = "uai-${local.env}"
  resource_group_name = azurerm_resource_group.management.name
}

# https://registry.terraform.io/modules/Azure/avm-ptn-alz-management/azurerm/latest
module "alz_management" {
  source  = "Azure/avm-ptn-alz-management/azurerm"
  version = "0.8.0"
  providers = {
    azurerm = azurerm.management
  }
  
  location                        = local.deployment.location
  resource_group_name             = azurerm_resource_group.management.name
  resource_group_creation_enabled = false
  enable_telemetry = false

  automation_account_identity = {
    type         = "SystemAssigned, UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.management.id]
  }

  data_collection_rules = {
    change_tracking = {
      name     = "dcr-change-tracking-${random_id.id.hex}"
      location = azurerm_resource_group.management.location
    }
    vm_insights = {
      name = "dcr-vm-insights-${random_id.id.hex}"
    }
    defender_sql = {
      name = "dcr-defender-sql-${random_id.id.hex}"
    }
  }

  log_analytics_solution_plans = [
    {
      product   = "OMSGallery/AgentHealthAssessment"
      publisher = "Microsoft"
    },
    {
      product   = "OMSGallery/AntiMalware"
      publisher = "Microsoft"
    },
    {
      product   = "OMSGallery/ChangeTracking"
      publisher = "Microsoft"
    },
    {
      product   = "OMSGallery/ContainerInsights"
      publisher = "Microsoft"
    },
  ]
  log_analytics_workspace_allow_resource_only_permissions    = true
  log_analytics_workspace_cmk_for_query_forced               = true
  log_analytics_workspace_daily_quota_gb                     = 1
  log_analytics_workspace_internet_ingestion_enabled         = true
  log_analytics_workspace_internet_query_enabled             = true
  log_analytics_workspace_name                               = "law-${local.env}"
  #log_analytics_workspace_reservation_capacity_in_gb_per_day = 100
  log_analytics_workspace_retention_in_days                  = 30
  log_analytics_workspace_sku                                = "PerGB2018"

  automation_account_name                    = azurerm_automation_account.aa.name
  linked_automation_account_creation_enabled = false

  user_assigned_managed_identities = {
    ama = {
      name = azurerm_automation_account.aa.name
    }
  }

  tags = local.env_tags
}

