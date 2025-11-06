deployment = {
  env               = "prd"
  app               = "alz"
  architecture_name = "alz-custom"
  location          = "centralus"
  regions           = [ "centralus", "westus" ]
  tenant_id         = "00000000-0000-0000-0000-000000000000"
}

vnet_offset = 1
snet_offset = 2

# "prd-rez-cus"      = "10.100.0.0/16" # Central US Platform Address Reservation
# "prd-rez-wus"      = "10.200.0.0/16" # West US Platform Address Reservation
# https://jodies.de/ipcalc?host=10.100.0.0&mask1=16&mask2=22

cidr_map = {
    # Platform
    "prd-alz-cus"      = "10.100.0.0/22"
    "prd-alz-wus"      = "10.200.0.0/22"

    # Workloads
    "prd-ops-cus"      = "10.100.4.0/22"
    "prd-ops-wus"      = "10.200.4.0/22"

    "dev-ops-cus"      = "10.100.8.0/22"
    "dev-ops-wus"      = "10.200.8.0/22"

    "prd-lab-cus"      = "10.100.12.0/22"
    "prd-lab-wus"      = "10.200.12.0/22"

    "dev-lab-cus"      = "10.100.16.0/22"
    "dev-lab-wus"      = "10.200.16.0/22"

    "sbx-lab-cus"      = "10.100.20.0/22"
    "sbx-lab-wus"      = "10.200.20.0/22"

    "sbx-poc-cus"      = "10.100.24.0/22"
    "sbx-poc-wus"      = "10.200.24.0/22"

    "sbx-net-cus"      = "10.100.28.0/22" # sbx-networking-sub
    "sbx-net-wus"      = "10.200.28.0/22" # sbx-networking-sub

    "sbx-sbx-cus"      = "10.100.32.0/22"
    "sbx-sbx-wus"      = "10.200.32.0/22"

    "sbx-palocorning-cus"      = "10.100.36.0/22" # sbx-networking-sub
    "sbx-palocorning-wus"      = "10.200.36.0/22" # sbx-networking-sub

    "sbx-palo-cus"      = "10.100.40.0/22" # sbx-networking-sub
    "sbx-palo-wus"      = "10.200.40.0/22" # sbx-networking-sub
}

# cidr_map = {
#     "rez_eus"          = "10.205.0.0/16"
#     "alz_cus"          = "10.201.0.0/20"
#     "alz"              = "10.200.0.0/20"
#     "prd-automation"   = "10.205.0.0/20" 
#     "prd-operations"   = "10.205.16.0/20"
#     "dev-operations"   = "10.205.32.0/20"
#     "sbx-sandbox"      = "10.205.64.0/20"
#     "sbx-networking"   = "10.205.80.0/20"
#     "sbx-corningpoc"   = "10.205.96.0/20"
# }

subscription_placement = {
  ##################################################################
  # Platform
  ##################################################################
  "alz-mgmt" = {
    subscription_id       = "a7bcaf9a-231f-41c2-a9c4-ed945958ff5a"
    management_group_name = "mg-alz-mgmt"
  }
  "alz-ident" = {
    subscription_id       = "3cb716a4-1360-4b44-a33e-6d2903bfebe4"
    management_group_name = "mg-alz-ident"
  }
  "alz-conn" = {
    subscription_id       = "91d97a43-2ca0-41d0-bad7-b37496e9a21d"
    management_group_name = "mg-alz-conn"
  }
  ##################################################################
  # Operations
  ##################################################################
  "prd-automation" = {
    subscription_id       = "00000000-0000-0000-0000-000000000000"
    management_group_name = "mg-shared-services"
  }
  "prd-operations" = {
    subscription_id       = "f052f076-c128-43d0-8806-a9eb36b12975"
    management_group_name = "mg-shared-services"
  }
  "dev-operations" = {
    subscription_id       = "4fe5bd79-4a59-4080-a282-e9e25f2f79b8"
    management_group_name = "mg-shared-services"
  }
  ##################################################################
  # Workload
  ##################################################################

  "prd-lab" = {
    subscription_id       = "01aefa56-8c01-4e69-bf3c-bf34148322fa"
    management_group_name = "mg-upper-workloads"
  }

  "dev-lab" = {
    subscription_id       = "3710619f-ad02-4d36-9377-1c2f12321959"
    management_group_name = "mg-lower-workloads"
  }

  ##################################################################
  # Sandbox
  ##################################################################
  "sbx-lab" = {
    subscription_id       = "85bbdfe3-abe5-46e3-bcc4-6d0afbf698b9"
    management_group_name = "mg-alz-sandbox"
  }
  "sbx-poc" = {
    subscription_id       = "93ef915d-5d93-4490-a6f4-d5234634461c"
    management_group_name = "mg-alz-sandbox"
  }

  "sbx-corning" = {
    subscription_id       = "66fc192a-1d12-4c67-96f0-d83ea77cb110"
    management_group_name = "mg-alz-sandbox"
  }

  "sbx-sandbox" = {
    subscription_id       = "6b162aed-3477-47a2-b1f2-4fcf8d4f8009"
    management_group_name = "mg-alz-sandbox"
  }

  ##################################################################
  # Sandbox - Networking
  ##################################################################
  "sbx-networking" = {
    subscription_id       = "f79d2be0-bb64-4211-a256-3149af5b3614"
    management_group_name = "mg-alz-sandbox"
  }

}