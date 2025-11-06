data "azurerm_user_assigned_identity" "uai" {
    name                = "${local.env_name}-uai-aks"
    resource_group_name = "${local.env_name}-rg"
}

data "azuredevops_project" "project" {
   name = var.azdo_config.project_name
}

resource "azuredevops_serviceendpoint_azurerm" "svc_endpoint" {
  project_id                             = data.azuredevops_project.project.id
  service_endpoint_name                  = "${local.env_name}-svc-aks"
  description                            = "Managed by Terraform"
  service_endpoint_authentication_scheme = "WorkloadIdentityFederation"
  credentials {
    serviceprincipalid = data.azurerm_user_assigned_identity.uai.client_id
  }
  azurerm_spn_tenantid      = var.subscription_config.tenant_id
  azurerm_subscription_id   = var.subscription_config.subscription_id
  azurerm_subscription_name = var.subscription_config.name
}

resource "azurerm_federated_identity_credential" "credential" {
  name                = "${local.env_name}-azdo-federated-identity"
  resource_group_name = "${local.env_name}-rg"
  parent_id           = data.azurerm_user_assigned_identity.uai.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = azuredevops_serviceendpoint_azurerm.svc_endpoint.workload_identity_federation_issuer
  subject             = azuredevops_serviceendpoint_azurerm.svc_endpoint.workload_identity_federation_subject
}