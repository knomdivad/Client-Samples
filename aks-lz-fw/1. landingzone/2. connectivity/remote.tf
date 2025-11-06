# Get the configuration settings of other subscriptions as required

## Example of remote state data source
#data "terraform_remote_state" "privdns" {
#  backend = "azurerm"
#  config = {
#    resource_group_name  = "rg-infops-prd-cc"
#    storage_account_name = "stccccvfgh"
#    container_name       = "tfstate"
#    key                  = "privdns-resolver.tfstate"
#  }
#}
