variable "environment" {
  description = "Environment name (e.g., dev, qa, prd)"
  type        = string
}

variable "account_name" {
  description = "Friendly name for the workload account"
  type        = string
}

variable "account_id" {
  description = "AWS account ID for this workload"
  type        = string
}

variable "application_name" {
  description = "Name of the application this account supports"
  type        = string
  default     = null
}

variable "cost_center" {
  description = "Cost center associated with this account"
  type        = string
  default     = null
}

variable "business_unit" {
  description = "Business unit associated with this account"
  type        = string
  default     = null
}

variable "region" {
  type        = string
  default     = "us-west-2"
}

variable "cloudtrail_bucket" {
  description = "Centralized CloudTrail bucket name (usually in Audit account). Leave empty to create a bucket here."
  type        = string
  default     = ""
}

variable "kms_key_arn" {
  description = "KMS Key ARN (not used) - left for compatibility"
  type        = string
  default     = null
}

variable "base_tags" {
  description = "Common inherited tags from environment level"
  type        = map(string)
  default     = {}
}

variable "additional_tags" {
  description = "Extra module-specific tags"
  type        = map(string)
  default     = {}
}
