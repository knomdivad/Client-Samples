variable "parent_organization" {
}

variable "workload_environments" {
  type = set(string)
}

variable "additional_root_OUs" {
  type = list(string)
}

variable "workloads_OU_name" {
  type = string
}

variable "platform_OU_name" {
  type = string
}

variable "platform_OUs" {
  type = list(string)
}
