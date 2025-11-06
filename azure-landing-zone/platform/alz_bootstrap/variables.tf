###########################################################
# Deployment
###########################################################
variable "deployment" {
  description = "Deployment configurations"
  type = object({
    suffix            = string
    location          = string
    env               = string
  })
  default = {
    suffix            = "infraops"
    location          = "eastus"
    env               = "ALZ"
  }
}

##########################################################
# Keyvault Permissions
##########################################################

variable "keyvault_certificate_permissions" {
  default = [
    "Create",
    "Delete",
    "DeleteIssuers",
    "Get",
    "GetIssuers",
    "Import",
    "List",
    "ListIssuers",
    "ManageContacts",
    "ManageIssuers",
    "SetIssuers",
    "Update",
    "Recover",
    "Restore",
    "Purge",
  ]
}

variable "keyvault_key_permissions" {
  default = [
    "Backup",
    "Create",
    "Decrypt",
    "Delete",
    "Encrypt",
    "Get",
    "Import",
    "List",
    "Purge",
    "Recover",
    "Restore",
    "Sign",
    "UnwrapKey",
    "Update",
    "Verify",
    "WrapKey",
  ]
}

variable "keyvault_secret_permissions" {
  default = [
    "Backup",
    "Delete",
    "Get",
    "List",
    "Purge",
    "Recover",
    "Restore",
    "Set",
  ]
}