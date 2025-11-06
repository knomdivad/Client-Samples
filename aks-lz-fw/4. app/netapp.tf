## User assigned identity for Azure NetApp Files ABC
resource "azurerm_user_assigned_identity" "abc-anf" {
  name                = "uaid-abc-anf-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.abc-app["stor"].name
  location            = local.location
  tags                = merge(local.tags, { project = "abc" })

  provider = azurerm.abc
}

## Azure NetApp Files Account ABC
resource "azurerm_netapp_account" "abc-anf" {
  name                = "anf-abc-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.abc-app["stor"].name
  location            = local.location
  tags                = merge(local.tags, { project = "abc" })

  identity {
    type = "UserAssigned"
    identity_ids = [
      azurerm_user_assigned_identity.abc-anf.id
    ]
  }

  provider = azurerm.abc
}

## Azure NetApp Files Snapshot Policy ABC
resource "azurerm_netapp_snapshot_policy" "abc-anf-snapshot-policy" {
  name                = "snapshot-policy-abc-prd-${local.short_location}"
  account_name        = azurerm_netapp_account.abc-anf.name
  resource_group_name = azurerm_resource_group.abc-app["stor"].name
  location            = local.location
  enabled             = true
  tags                = merge(local.tags, { project = "abc" })

  hourly_schedule {
    snapshots_to_keep = 4
    minute            = 15
  }

  daily_schedule {
    snapshots_to_keep = 2
    hour              = 20
    minute            = 15
  }

  weekly_schedule {
    snapshots_to_keep = 1
    days_of_week      = ["Friday"]
    hour              = 23
    minute            = 0
  }

  monthly_schedule {
    snapshots_to_keep = 1
    days_of_month     = [1, 15]
    hour              = 5
    minute            = 45
  }

  provider = azurerm.abc
}

## Azure NetApp Files Capacity Pool ABC
resource "azurerm_netapp_pool" "abc-anf-pool" {
  name                = "pool-abc-prd-${local.short_location}"
  account_name        = azurerm_netapp_account.abc-anf.name
  resource_group_name = azurerm_resource_group.abc-app["stor"].name
  location            = local.location
  size_in_tb          = 2
  service_level       = "Premium"
  tags                = merge(local.tags, { project = "abc" })

  provider = azurerm.abc
}

## User assigned identity for Azure NetApp Files DEF
resource "azurerm_user_assigned_identity" "def-anf" {
  name                = "uaid-def-anf-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.def-app["stor"].name
  location            = local.location
  tags                = merge(local.tags, { project = "def" })

  provider = azurerm.def
}

## Azure NetApp Files Account DEF
resource "azurerm_netapp_account" "def-anf" {
  name                = "anf-def-prd-${local.short_location}"
  resource_group_name = azurerm_resource_group.def-app["stor"].name
  location            = local.location
  tags                = merge(local.tags, { project = "def" })

  identity {
    type = "UserAssigned"
    identity_ids = [
      azurerm_user_assigned_identity.def-anf.id
    ]
  }

  provider = azurerm.def
}

## Azure NetApp Files Snapshot Policy ABC
resource "azurerm_netapp_snapshot_policy" "def-anf" {
  name                = "snapshot-policy-def-prd-${local.short_location}"
  account_name        = azurerm_netapp_account.def-anf.name
  resource_group_name = azurerm_resource_group.def-app["stor"].name
  location            = local.location
  enabled             = true
  tags                = merge(local.tags, { project = "def" })

  hourly_schedule {
    snapshots_to_keep = 4
    minute            = 15
  }

  daily_schedule {
    snapshots_to_keep = 2
    hour              = 20
    minute            = 15
  }

  weekly_schedule {
    snapshots_to_keep = 1
    days_of_week      = ["Friday"]
    hour              = 23
    minute            = 0
  }

  monthly_schedule {
    snapshots_to_keep = 1
    days_of_month     = [1, 15]
    hour              = 5
    minute            = 45
  }

  provider = azurerm.def
}

## Azure NetApp Files Capacity Pool DEF
resource "azurerm_netapp_pool" "def-anf-pool" {
  name                = "pool-def-prd-${local.short_location}"
  account_name        = azurerm_netapp_account.def-anf.name
  resource_group_name = azurerm_resource_group.def-app["stor"].name
  location            = local.location
  size_in_tb          = 3
  service_level       = "Premium"
  tags                = merge(local.tags, { project = "def" })

  provider = azurerm.def
}