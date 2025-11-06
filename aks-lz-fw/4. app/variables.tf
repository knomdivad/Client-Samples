variable "regions" {
  description = <<EOD
Map of clusters to create
```
regions = [
  {
    name = "central"
    abc_address_space = "10.27.12.0/21"
    def_address_space = "10.27.16.0/21"
  },
  {
    name = "east"
    abc_address_space = "10.27.148.0/21"
    def_address_space = "10.27.152.0/21"
]
EOD
  type = list(object({
    name        = string
    abc_space   = map(list(string))
    def_space = map(list(string))
  }))
}

variable "containers" {
  description = <<EOD
Map of containers to create
```
containers = [
  {
    name = "common"
    vm_sku = "Standard_D2ads_v5"
    auto_scaling = false
    min_nodes = 1
    max_nodes = 1
  },
  {
    name = "key"
    vm_sku = "Standard_D2ls_v5"
    auto_scaling = true
    min_nodes = 1
    max_nodes = 6
]
EOD
  type        = map(any)
  #    name   = string
  #    vm_sku = string
  #    auto_scaling = bool
  #    min_nodes = number
  #    max_nodes = number
  #  }))
}

variable "def_containers" {
  description = <<EOD
Map of containers to create
```
def_containers = [
  {
    name = "common"
    project = "abc"
    vm_sku = "Standard_D2ads_v5"
    auto_scaling = false
    min_nodes = 1
    max_nodes = 1
  },
  {
    name = "key"
    vm_sku = "Standard_D2ls_v5"
    auto_scaling = true
    min_nodes = 1
    max_nodes = 6
]
EOD
  type        = map(any)
  #    name   = string
  #    vm_sku = string
  #    auto_scaling = bool
  #    min_nodes = number
  #    max_nodes = number
  #  }))
}

variable "environment" {
  description = "The infrastructure environment"
  type        = string
  default     = "prd"
}

variable "location" {
  description = "The region for deployment"
  type        = string
  default     = "centralus"
}

variable "short_location" {
  description = "The short region for deployment"
  type        = string
  default     = "cnc"
}

variable "tags" {
  description = "value of tags to be applied to resources"
  default     = null
}

variable "subscription_id" {
  description = "The subscription id to deploy to"
  type        = string
}