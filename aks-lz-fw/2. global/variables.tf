variable "regions" {
  description = <<EOD
Map of regions to create
```
regions = [
  {
    name = "central"
    address_space = "10.27.1.0/24"
  },
  {
    name = "east"
    address_space = "10.27.2.0/24"
]
EOD
  type = list(object({
    name          = string
    address_space = string
  }))
}

variable "environment" {
  description = "The infrastructure environment"
  type        = string
  default     = "prd"
}

variable "tags" {
  description = "value of tags to be applied to resources"
  default     = null
}

variable "subscription_id" {
  description = "The subscription id to deploy to"
  type        = string
}