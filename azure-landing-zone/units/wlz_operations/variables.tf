###########################################################
# Deployment
###########################################################
variable "deployment" {
  description = "Deployment configurations"
  type = object({
    env                = string
    app                = string
    deploy_storage     = bool
    deploy_appinsights = bool
  })
}

variable "subscription_config" {
  type = map(object({
    subscription_id  = string
    location         = string
   }))
}

###########################################################
# Network Configurations
###########################################################

variable "snet_config" {
  type = map(object({
    name        = string
    snet        = string
    netnum      = number
    delegations = optional(string, "")
    actions     = optional(list(string), [])
    default_nsg = optional(bool, true)
  }))

  default = {
    snet_ops = {
      name        = "snet-ops"
      snet        = "subnet_24_1"
      netnum      = -1
      delegations = ""
      actions     = []
      default_nsg = true
    }
    snet_bast = {
      name        = "snet-bast"
      snet        = "subnet_24_2"
      netnum      = 0
      delegations = ""
      actions     = []
      default_nsg = true
    }
    snet_pe = {
      name        = "snet-pe"
      snet        = "subnet_24_2"
      netnum      = 1
      delegations = ""
      actions     = []
      default_nsg = true
    }
    snet_gh = {
      name        = "snet-gh"
      snet        = "subnet_24_5"
      netnum      = 0
      delegations = "GitHub.Network/networkSettings"
      actions     = ["Microsoft.Network/virtualNetworks/subnets/action"]
      default_nsg = false
    }
    snet_azdo = {
      name        = "snet-azdo"
      snet        = "subnet_24_5"
      netnum      = 1
      delegations = "Microsoft.ContainerInstance/containerGroups"
      actions     = []
      default_nsg = true
    }
  }
}



###########################################################
# CIDR Offset
###########################################################

variable "cidr_offset" {
  type = number
  default = 2
}

variable "snet_offset" {
  type = number
  default = 2
}
###########################################################
# Azue Location Map
###########################################################

variable "location_map" {
  type        = map(string)
  description = "A mapping from Azure location/region to abbreviation"

default = {
    "East US"              = "EUS"
    "eastus"               = "EUS"
    "East US 2"            = "EU2"
    "eastus2"              = "EU2"
    "Central US"           = "CUS"
    "centralus"            = "CUS"
    "North Central US"     = "NCU"
    "northcentralus"       = "NCU"
    "South Central US"     = "SCU"
    "southcentralus"       = "SCU"
    "West US"              = "WUS"
    "westus"               = "WUS"
    "West US 2"            = "WU2"
    "westus2"              = "WU2"
    "West US 3"            = "WU3"
    "westus3"              = "WU3"
    "Canada Central"       = "CAC"
    "canadacentral"        = "CAC"
    "Canada East"          = "CAE"
    "canadaeast"           = "CAE"
    "Brazil South"         = "BRS"
    "brazilsouth"          = "BRS"
    "Brazil Southeast"     = "BRSE"
    "brazilsoutheast"      = "BRSE"
    "North Europe"         = "NEU"
    "northeurope"          = "NEU"
    "West Europe"          = "WEU"
    "westeurope"           = "WEU"
    "France Central"       = "FRC"
    "francecentral"        = "FRC"
    "France South"         = "FRS"
    "francesouth"          = "FRS"
    "UK South"             = "UKS"
    "uksouth"              = "UKS"
    "UK West"              = "UKW"
    "ukwest"               = "UKW"
    "Germany West Central" = "GWC"
    "germanywestcentral"   = "GWC"
    "Germany North"        = "GNO"
    "germanynorth"         = "GNO"
    "Norway East"          = "NOE"
    "norwayeast"           = "NOE"
    "Norway West"          = "NOW"
    "norwaywest"           = "NOW"
    "Switzerland North"    = "SZN"
    "switzerlandnorth"     = "SZN"
    "Switzerland West"     = "SZW"
    "switzerlandwest"      = "SZW"
    "Sweden Central"       = "SEC"
    "swedencentral"        = "SEC"
    "Sweden South"         = "SES"
    "swedensouth"          = "SES"
    "Italy North"          = "ITN"
    "italynorth"           = "ITN"
    "Spain Central"        = "SPC"
    "spaincentral"         = "SPC"
    "Poland Central"       = "PLC"
    "polandcentral"        = "PLC"
    "Austria East"         = "ATE"
    "austriaeast"          = "ATE"
    "East Asia"            = "EAS"
    "eastasia"             = "EAS"
    "Southeast Asia"       = "SEA"
    "southeastasia"        = "SEA"
    "Japan East"           = "JPE"
    "japaneast"            = "JPE"
    "Japan West"           = "JPW"
    "japanwest"            = "JPW"
    "Korea Central"        = "KRC"
    "koreacentral"         = "KRC"
    "Korea South"          = "KRS"
    "koreasouth"           = "KRS"
    "Australia East"       = "AUE"
    "australiaeast"        = "AUE"
    "Australia Southeast"  = "AUS"
    "australiasoutheast"   = "AUS"
    "Australia Central"    = "AUC"
    "australiacentral"     = "AUC"
    "Australia Central 2"  = "AU2"
    "australiacentral2"    = "AU2"
    "India Central"        = "INC"
    "centralindia"         = "INC"
    "India South"          = "INS"
    "southindia"           = "INS"
    "India West"           = "INW"
    "westindia"            = "INW"
    "China East"           = "CNE"
    "chinaeast"            = "CNE"
    "China East 2"         = "CNE2"
    "chinaeast2"           = "CNE2"
    "China North"          = "CNN"
    "chinanorth"           = "CNN"
    "China North 2"        = "CNN2"
    "chinanorth2"          = "CNN2"
    "UAE Central"          = "UAC"
    "uaecentral"           = "UAC"
    "UAE North"            = "UAN"
    "uaenorth"             = "UAN"
    "South Africa North"   = "SAN"
    "southafricanorth"     = "SAN"
    "South Africa West"    = "SAW"
    "southafricawest"      = "SAW"
    "Israel Central"       = "ISC"
    "israelcentral"        = "ISC"
    "Qatar Central"        = "QTC"
    "qatarcentral"         = "QTC"
    "Jio India Central"    = "JIC"
    "jioindiacentral"      = "JIC"
    "Jio India West"       = "JIW"
    "jioindiawest"         = "JIW"
    "US DoD Central"       = "USDC"
    "usdodcentral"         = "USDC"
    "US DoD East"          = "USDE"
    "usdodeast"            = "USDE"
    "US Gov Arizona"       = "USGA"
    "usgovarizona"         = "USGA"
    "US Gov Texas"         = "USGT"
    "usgovtexas"           = "USGT"
    "US Gov Virginia"      = "USGV"
    "usgovvirginia"        = "USGV"
    "US Gov Iowa"          = "USGI"
    "usgoviowa"            = "USGI"
}
}