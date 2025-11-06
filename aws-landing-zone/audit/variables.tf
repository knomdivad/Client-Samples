variable "accounts" {

}

variable "services" {

}

variable "bucket_prefix" {
  type    = string
  default = "mgmt-"
}


variable "region" {
  type = string
}

variable "root_OU" {
  type = string
}

variable "organization" {
}
