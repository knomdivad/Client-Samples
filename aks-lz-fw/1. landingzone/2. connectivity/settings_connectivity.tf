# Configure custom connectivity resources settings
locals {
  configure_connectivity_resources = {
    settings = {
      # Create vnet hub/spoke resources
      hub_networks = [
        
        {
          enabled = true
          config = {
            address_space                   = ["10.16.0.0/24", ]
            location                        = var.primary_location
            link_to_ddos_protection_plan    = var.enable_ddos_protection
            dns_servers                  = []
            bgp_community                = ""
            subnets                      = []
            enable_hub_network_mesh_peering = false
          }
        },
        {
          enabled = true
          config = {
            address_space                   = ["10.16.128.0/24", ]
            location                        = var.secondary_location
            link_to_ddos_protection_plan    = var.enable_ddos_protection
            dns_servers                  = []
            bgp_community                = ""
            subnets                      = []
            enable_hub_network_mesh_peering = false
          }
        },
      ]
      # Do not create an Virtual WAN resources
      vwan_hub_networks = []
      # Enable DDoS protection plan in the primary location
      ddos_protection_plan = {
        enabled = var.enable_ddos_protection
      }
      # DNS will be deployed with default settings
      dns = {
        enabled = true
        config = {
          private_link_locations                                  = [var.primary_location, var.secondary_location]
          private_dns_zones                                       = []
          enable_private_dns_zone_virtual_network_link_on_hubs    = true
          enable_private_dns_zone_virtual_network_link_on_spokes  = true
        }
      }
    }
    # Set the default location
    location = var.primary_location
    # Create a custom tags input
    tags = var.connectivity_resources_tags
  }
}