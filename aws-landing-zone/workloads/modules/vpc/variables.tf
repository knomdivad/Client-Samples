variable "region" {
  type    = string
  default = "us-west-2"
}

variable "environment" {
  description = "Deployment environment (e.g. dev, prd)"
  type        = string
}

variable "account_name" {
  description = "Owning account name"
  type        = string
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
}

variable "application_name" {
  description = "Application or workload name"
  type        = string
}

variable "business_unit" {
  description = "Owning business unit"
  type        = string
}

#variable "base_tags" {
 # description = "Common inherited tags from environment level"
 # type        = map(string)
  #default     = {}
#}

variable "additional_tags" {
  description = "Extra module-specific tags"
  type        = map(string)
  default     = {}
}

variable "vpc_cidr" {}
variable "azs" { type = list(string) }

variable "compute_cidrs" { type = list(string) }
variable "data_cidrs" { type = list(string) }
variable "endpoints_cidrs" { type = list(string) }
variable "nat_cidrs" { type = list(string) }
variable "reserved_cidr" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}


variable "allow_data_internet" {
  type    = bool
  default = false
}

# Flow Logs
variable "flow_log_retention_days" {
  type    = number
  default = 90
}
variable "flow_log_role_arn" {
  type    = string
  default = ""
}

# TGW
variable "enable_tgw_routing" {
  type    = bool
  default = false
}

variable "tgw_destination_cidr" {
  description = "CIDR block to route to Transit Gateway"
  type        = string
  default     = "10.0.0.0/8"  # Adjust to your needs
}
variable "transit_gateway_id" {
  type    = string
  default = ""
}
variable "hub_cidr" {
  description = "CIDR range of the hub network reachable via Transit Gateway (required if TGW routing is enabled)"
  type        = string
  default     = ""
  validation {
    condition     = var.enable_tgw_routing == false || (length(var.hub_cidr) > 0)
    error_message = "You must provide a hub_cidr value when enable_tgw_routing is true."
  }
}