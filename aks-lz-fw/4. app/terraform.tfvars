regions = [
  {
    name = "central"
    abc_space = {
      aks    = ["10.27.8.0/21","10.27.24.0/21"]
      common = ["10.27.16.0/21"]
    }
    def_space = {
      aks    = ["10.27.40.0/21","10.27.56.0/21"]
      common = ["10.27.48.0/21"]
    }
  },
  {
    name = "east"
    abc_space = {
      aks    = ["10.27.152.0/21","10.27.168.0/21"]
      common = ["10.27.160.0/21"]
    }
    def_space = {
      aks    = ["10.27.184.0/21","10.27.200.0/21"]
      common = ["10.27.192.0/21"]
    }
  }
]
containers = {
  common = {
    name         = "common"
    vm_sku       = "Standard_DS2_v2"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
  nexus = {
    name         = "nexus"
    vm_sku       = "Standard_D4ls_v5"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
  key = {
    name         = "key"
    vm_sku       = "Standard_D4ls_v5"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
  db = {
    name         = "db"
    vm_sku       = "Standard_DS2_v2"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
  search = {
    name         = "search"
    vm_sku       = "Standard_E2s_v3"
    auto_scaling = true
    min_nodes    = 3
    max_nodes    = 18
  }
  graph = {
    name         = "graph"
    vm_sku       = "Standard_D4ads_v5"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
  etl = {
    name         = "etl"
    vm_sku       = "Standard_D4_v5"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
  superset = {
    name         = "superset"
    vm_sku       = "Standard_D2ads_v5"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 2
  }
}
def_containers = {
  openmetdata = {
    name         = "openmetadata"
    vm_sku       = "Standard_D8ads_v5"
    auto_scaling = true
    min_nodes    = 1
    max_nodes    = 3
  }
  minio = {
    name         = "minio"
    vm_sku       = "Standard_D8ads_v5"
    auto_scaling = true
    min_nodes    = 4
    max_nodes    = 8
  }
  doris = {
    name         = "doris"
    vm_sku       = "Standard_D16ads_v5"
    auto_scaling = true
    min_nodes    = 4
    max_nodes    = 8
  }
}
subscription_id = "xxxxx"