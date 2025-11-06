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

variable "additional_tags" {
  description = "Optional extra tags to merge"
  type        = map(string)
  default     = {}
  
}
variable "base_tags" {
  description = "Common inherited tags from environment level"
  type        = map(string)
  default     = {}
}
variable "vpc_id" {
  type = string
}

variable "databricks_allowed_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "glue_allowed_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "tags" {
  type    = map(string)
  default = {}
}