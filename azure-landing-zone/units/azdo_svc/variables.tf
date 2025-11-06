####################################################
# Deployment
####################################################

variable "deployment" {
  type = object({
    environment     = string
    location        = string
    app             = string
    wlz             = string
  })
    default = {
        environment = "dev"
        app         = "stargate"
        location    = "centralus"
        wlz         = "app-azdo"
    }
}

variable "subscription_config"{
    type = object({
        subscription_id = string
        tenant_id       = string
        name            = string
    })
    default = {
        subscription_id = "54499546-bb96-4f6f-ada1-8f60b89a9772"
        tenant_id       = "401e09a6-5840-4b75-af14-8c5b7b9fc8ee"
        name            = "dev-omsnic-app-sub"
    }
}

variable "azdo_config" {
    type = object({
        org_service_url = string
        project_name      = string
    })
    default = {
      org_service_url      = "https://dev.azure.com/OMS-FORT/"
      project_name         = "OMSNIC-Fortress-Website"
    }
}