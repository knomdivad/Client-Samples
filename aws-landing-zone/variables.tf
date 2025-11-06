variable "account_product_id" {
  type    = string
  default = "prod-000000000"
}

variable "platform_OU_name" {
  type    = string
  default = "Platform"
}

variable "workload_OU_name" {
  type    = string
  default = "Workloads"
}

variable "connectivity_OU_name" {
  type    = string
  default = "Connectivity"
}

variable "large_workload_OU_name" {
  type    = string
  default = "Large"
}

variable "accounts" {
  default = {
    audit       = "000000000000"
    management  = "111111111111"
    log_archive = "222222222222"
  }
}

// FMS may cause issues in other regions 
variable "region" {
  type    = string
  default = "us-west-2"
}

variable "secondary_region" {
  type    = string
  default = "us-east-1"
}

variable "services" {
  default = {
    detective = {
      enabled = true
    }
    guard_duty = {
      enabled = true
    }
    inspector = {
      enabled = true
    }
    macie = {
      enabled = true
    }
  }
}
