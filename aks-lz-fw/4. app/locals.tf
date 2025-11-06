locals {
  # Common tags for all resources
  tags = merge(var.tags, {
    devops           = "github.com/knomdivad/Client-Samples/aks-lz-fw"
    cost_center      = "company"
    operations_team  = "dl-cloud-ops@company.com"
    environment      = var.environment
  })

  region         = terraform.workspace == "central" ? 0 : 1
  location       = terraform.workspace == "central" ? "centralus" : "eastus"
  short_location = terraform.workspace == "central" ? "cnc" : "cne"
  app_rgs        = ["aks", "conn", "stor"]
  node_pools     = ["common", "nexus", "key", "db", "search", "graph", "etl", "superset"]
  def_nodes    = ["openmetadata", "minio", "doris"]
}