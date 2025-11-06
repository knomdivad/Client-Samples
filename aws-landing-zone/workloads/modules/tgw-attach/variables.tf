variable "region" {
  description = "AWS region for deployment"
  type        = string
  default = "us-west-2"
}

variable "datalake_role_arn" {
  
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
  description = "Extra module-specific tags"
  type        = map(string)
  default     = {}
}


variable "remote_state_bucket" {
  description = "S3 bucket name for remote state of the Transit Gateway module"
  type        = string
  
}

variable "remote_state_key" {
  description = "S3 key for remote state of the Transit Gateway module"
  type        = string
}

variable "remote_state_region" {  
  description = "AWS region for remote state of the Transit Gateway module"
  type        = string
  
}

variable "vpc_id" {
  description = "VPC ID for this workload"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs (one per AZ recommended) for TGW attachment"
  type        = list(string)
}


variable "associate_to_tgw_route_table" {
  description = "Whether to associate attachment to TGW route table"
  type        = bool
  default     = true
}

variable "propagate_to_tgw_route_table" {
  description = "Whether to propagate routes to TGW route table"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}