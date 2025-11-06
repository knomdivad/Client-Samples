# Create nodes for the ABC AKS cluster
resource "azurerm_kubernetes_cluster_node_pool" "abc" {
  for_each = var.containers
  name     = each.value.name
  vm_size  = each.value.vm_sku
  tags     = merge(local.tags, { project = "abc" })

  enable_auto_scaling   = each.value.auto_scaling
  kubernetes_cluster_id = azurerm_kubernetes_cluster.abc.id
  vnet_subnet_id        = azurerm_subnet.abc-aks[each.value.name].id

  max_count  = each.value.max_nodes
  min_count  = each.value.min_nodes
  node_count = each.value.min_nodes
  os_sku     = "AzureLinux"

  node_taints = ["workload=${each.value.name}:NoSchedule"]

  provider = azurerm.abc

  lifecycle {
    ignore_changes = [node_count, max_count]
  }
}

# Create nodes for the DEF AKS cluster
resource "azurerm_kubernetes_cluster_node_pool" "def" {
  for_each = var.containers
  name     = each.value.name
  vm_size  = each.value.vm_sku
  tags     = merge(local.tags, { project = "def" })

  enable_auto_scaling   = each.value.auto_scaling
  kubernetes_cluster_id = azurerm_kubernetes_cluster.def.id
  vnet_subnet_id        = azurerm_subnet.def-aks[each.value.name].id

  max_count  = each.value.max_nodes
  min_count  = each.value.min_nodes
  node_count = each.value.min_nodes
  os_sku     = "AzureLinux"

  node_taints = ["workload=${each.value.name}:NoSchedule"]

  provider = azurerm.def

  lifecycle {
    ignore_changes = [node_count, max_count]
  }
}

# Create nodes for the DEF AKS cluster
resource "azurerm_kubernetes_cluster_node_pool" "def2" {
  for_each = var.def_containers
  name     = each.value.name
  vm_size  = each.value.vm_sku
  tags     = merge(local.tags, { project = "def" })

  enable_auto_scaling   = each.value.auto_scaling
  kubernetes_cluster_id = azurerm_kubernetes_cluster.def.id
  vnet_subnet_id        = azurerm_subnet.def-aks2[each.value.name].id

  max_count  = each.value.max_nodes
  min_count  = each.value.min_nodes
  node_count = each.value.min_nodes
  os_sku     = "AzureLinux"

  node_taints = each.value.name == "doris" ? [] : ["workload=${each.value.name}:NoSchedule"]

  provider = azurerm.def

  lifecycle {
    ignore_changes = [node_count, max_count]
  }
}