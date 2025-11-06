# https://github.com/Azure/terraform-azurerm-avm-ptn-virtualwan
# https://registry.terraform.io/modules/Azure/avm-ptn-virtualwan/azurerm/latest

module "avm-ptn-virtualwan" {
  source  = "Azure/avm-ptn-virtualwan/azurerm"
  version = "0.13.0"
  providers = {
    azurerm = azurerm.conn
  }
  enable_telemetry    = false
  resource_group_name            = local.resource_group_name
  create_resource_group          = true
  virtual_wan_name               = local.virtual_wan_name
  virtual_wan_tags               = local.env_tags
  location                       = local.deployment.location
  type                           = "Standard"
  allow_branch_to_branch_traffic = true
  tags                           = local.env_tags
  
  virtual_hubs = {
      (local.vwan_config["centralus"].virtual_hub_key) = {
        name           = local.vwan_config["centralus"].virtual_hub_name
        location       = "centralus"
        resource_group = local.resource_group_name
        address_prefix = local.vwan_config["centralus"].vwan_cidr

        hub_routing_preference = "ASPath"
        tags           = local.env_tags
      }
      (local.vwan_config["westus"].virtual_hub_key) = {
        name           = local.vwan_config["westus"].virtual_hub_name
        location       = "westus"
        resource_group = local.resource_group_name
        address_prefix = local.vwan_config["westus"].vwan_cidr

        hub_routing_preference = "ASPath"
        tags           = local.env_tags
      }
    }
  
  # vpn_gateways = {
  #   ("prd-alz-vhub-vpn-gw") = { #hardcoded for now as this was not factored to have "region" in the key
  #     name            = local.vwan_config["eastus"].vpn_gateways_name
  #     virtual_hub_key = local.vwan_config["eastus"].virtual_hub_key
  #     tags            = local.env_tags
  #   }
  #   (local.vwan_config["westus"].vpn_gateways_key) = {
  #     name            = local.vwan_config["westus"].vpn_gateways_name
  #     virtual_hub_key = local.vwan_config["westus"].virtual_hub_key
  #     tags            = local.env_tags
  #   }
  # }

  #https://github.com/Azure/terraform-azurerm-avm-ptn-virtualwan#-vpn_sites
  # vpn_sites = {
  #   "eus-vhub-vpn-site" = {
  #     name            = "vhub-vpn-site-dgs-eus"
  #     virtual_hub_key = local.vwan_config["eastus"].virtual_hub_key
  #     tags            = local.env_tags

  #     links = [{
  #       name          = "dgs-link-01"
  #       provider_name = "Palo Alto"
  #       ip_address    = "64.9.169.5"
  #       bgp = {
  #        asn = 65001
  #        peering_address = "169.254.50.210"
  #       }
  #     }]
  #     address_cidrs = var.vpn_cidr
  #   }
  #     "wus-vhub-vpn-site" = {
  #       name            = "vhub-vpn-site-dgs-wus"
  #       virtual_hub_key = local.vwan_config["westus"].virtual_hub_key
  #       tags            = local.env_tags

  #       links = [{
  #         name          = "dgs-link-02"
  #         provider_name = "Palo Alto"
  #         ip_address    = "64.9.169.5"
  #         bgp = {
  #         asn = 65001
  #         peering_address = "169.254.50.214"
  #         }
  #       }]
  #       address_cidrs = var.vpn_cidr
  #     }
  # }
  # https://github.com/Azure/terraform-azurerm-avm-ptn-virtualwan#-vpn_site_connections
  # vpn_site_connections = {
  #   "dgs-vpn01" = {
  #     name                = "eus-vhub-vpn-conn01"
  #     vpn_gateway_key     = "prd-alz-vhub-vpn-gw" #hardcoded for now as this was not factored to have "region" in the key
  #     remote_vpn_site_key = "eus-vhub-vpn-site"

  #     vpn_links = [{
  #       name                 = "dgs-link-01"
  #       provider_name        = "Palo Alto"
  #       vpn_site_key         = "eus-vhub-vpn-site"
  #       shared_key           = "F3mEnQPf594a2w1VLdkOeh"
  #       vpn_site_link_number = 0
  #       protocol_type        = "IKEv2"
  #       bgp_enabled          = true
  #       ip_sec_policy = {
  #         dh_group                 = "DHGroup14"
  #         ike_encryption_algorithm = "AES256"
  #         ike_integrity_algorithm  = "SHA256"
  #         encryption_algorithm     = "AES256"
  #         pfs_group                = "PFS22048"
  #         sa_lifetime_seconds      = "28800"
  #       }
  #      routing = {
  #         associated_route_table = "/subscriptions/660b28d8-af48-4ca0-a87b-7a85c081abbc/resourceGroups/prd-alz-vwan-eus-rg/providers/Microsoft.Network/virtualHubs/prd-alz-vhub-eus/hubRouteTables/defaultRouteTable"
  #         propagated_route_table = {
  #           labels = ["default"]
  #           route_table_ids = ["/subscriptions/660b28d8-af48-4ca0-a87b-7a85c081abbc/resourceGroups/prd-alz-vwan-eus-rg/providers/Microsoft.Network/virtualHubs/prd-alz-vhub-eus/hubRouteTables/defaultRouteTable"]
  #         }
  #       }
  #     }]
  #   }
  #   "dgs-vpn02" = {
  #     name                = "wus-vhub-vpn-conn01"
  #     vpn_gateway_key     = "prd-alz-vhub-vpn-gw-wus" #hardcoded for now as this was not factored to have "region" in the key
  #     remote_vpn_site_key = "wus-vhub-vpn-site"

  #     vpn_links = [{
  #       name                 = "dgs-link-02"
  #       provider_name        = "Palo Alto"
  #       vpn_site_key         = "wus-vhub-vpn-site"
  #       shared_key           = "w8JpTzQ2vL1sXy9BfR6cUa"
  #       vpn_site_link_number = 0
  #       protocol_type        = "IKEv2"
  #       bgp_enabled          = true
  #       ip_sec_policy = {
  #         dh_group                 = "DHGroup14"
  #         ike_encryption_algorithm = "AES256"
  #         ike_integrity_algorithm  = "SHA256"
  #         encryption_algorithm     = "AES256"
  #         pfs_group                = "PFS22048"
  #         sa_lifetime_seconds      = "28800"
  #       }
  #      routing = {
  #         associated_route_table = "/subscriptions/660b28d8-af48-4ca0-a87b-7a85c081abbc/resourceGroups/prd-alz-vwan-wus-rg/providers/Microsoft.Network/virtualHubs/prd-alz-vhub-wus/hubRouteTables/defaultRouteTable"
  #         propagated_route_table = {
  #           labels = ["default"]
  #           route_table_ids = ["/subscriptions/660b28d8-af48-4ca0-a87b-7a85c081abbc/resourceGroups/prd-alz-vwan-wus-rg/providers/Microsoft.Network/virtualHubs/prd-alz-vhub-wus/hubRouteTables/defaultRouteTable"]
  #         }
  #       }
  #     }]
  #   }
  # }
  # https://github.com/Azure/terraform-azurerm-avm-ptn-virtualwan?tab=readme-ov-file#-expressroute_gateways
  # expressroute_gateways = {
  #   "dgs-expressroute-gateway" = {
  #     name            = "dgs-expressroute-gateway"
  #     virtual_hub_key = local.vwan_config["eastus"].virtual_hub_key
  #     sku             = "Standard"
  #     tags            = local.env_tags
  #     scale_units     = 5
  #     tags            = local.env_tags
  #   }
  # }

  # # https://github.com/Azure/terraform-azurerm-avm-ptn-virtualwan?tab=readme-ov-file#-er_circuit_connections

  # er_circuit_connections = {
  #   "dgs-expressroute-connection" = {
  #     name                             = "dgs-expressroute-connection"
  #     express_route_gateway_key        = "dgs-expressroute-gateway"
  #     express_route_circuit_peering_id = azurerm_express_route_circuit_peering.erpeer_eus.id
  #     authorization_key                = "e7278bed-7d20-46b1-b70a-32cb35e5e1a3"
  #     routing_weight                   = 10
  #   }
  # }
 }