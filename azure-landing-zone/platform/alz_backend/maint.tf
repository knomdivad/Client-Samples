# Define the Key Vault
data "azurerm_key_vault" "config_kv" {
  name                = var.deployment_backend.kv_name
  resource_group_name = var.deployment_backend.kv_rg
}

# Fetch the secret from Key Vault
data "azurerm_key_vault_secret" "config_secrets" {
  name         = var.deployment_backend.secret_name
  key_vault_id = data.azurerm_key_vault.config_kv.id
}

resource "local_file" "shared_config" {
  filename = "${path.module}/../alz_common/alz_backend_shared.tf"

  content  = templatefile("${path.module}/templates/alz_backend_shared_tf.tfpl", {
    rgname               = local.alz.state_config.resource_group_name
    storage_account_name = local.alz.state_config.storage_account_name
    container_name       = local.alz.state_config.container_name
    storage_key          = "${local.alz.prefix}.alz.common.tfstate"
    subscription_id      = local.alz.state_config.subscription_id
    tenantid             = local.alz.state_config.tenant_id
    client_id            = local.alz.state_config.client_id
    client_secret        = local.alz.state_config.client_secret
  })
}

resource "local_file" "backend_config" {
  for_each = { for key, value in var.backend_config : key => value if value.backend == true }

  filename = "${path.module}/../${each.value.path}/alz_backend_${each.value.name}.tf"

  content  = templatefile("${path.module}/templates/alz_backend_tf.tfpl", {
    rgname               = local.alz.state_config.resource_group_name
    storage_account_name = local.alz.state_config.storage_account_name
    container_name       = local.alz.state_config.container_name
    storage_key          = "${local.alz.prefix}.alz.${each.key}.tfstate"
    storage_key_shared   = "${local.alz.prefix}.alz.common.tfstate"
    subscription_id      = local.alz.state_config.subscription_id
    tenantid             = local.alz.state_config.tenant_id
    client_id            = local.alz.state_config.client_id
    client_secret        = local.alz.state_config.client_secret
  })
}

resource "local_file" "provider" {
  for_each = var.backend_config

  # filename = "${path.module}/rendered/alz_provider_${each.value.name}.tf"
  filename = "${path.module}/../${each.value.path}/alz_provider_${each.value.name}.tf"

  content  = templatefile("${path.module}/templates/alz_provider_tf.tfpl", {
    alias           = "${each.value.alias}"
    subscription_id = "${lookup(local.alz.sub, each.value.sub_key)}"
    tenantid        = local.alz.client_config.tenant_id
    client_id       = local.alz.client_config.client_id
    client_secret   = local.alz.client_config.client_secret
  })
}