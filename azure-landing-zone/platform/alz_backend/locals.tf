locals {
  secret_data = jsondecode(data.azurerm_key_vault_secret.config_secrets.value)
  alz = {
    prefix        = local.secret_data.alz_config.prefix
    sub           = local.secret_data.alz_config.alz_subscriptions
    client_config = local.secret_data.alz_config.client_config
    state_config  = local.secret_data.alz_config.state_config
  }
}

# output "secret_data" {
#   value     = nonsensitive(local.secret_data)
# }