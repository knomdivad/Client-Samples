locals {
  vnets = {
    "secure_spoke" = {
      name          = "${local.env_name}-${local.app_name}${local.location_shortname}-vnet"
      address_space = [local.vnet_cidr]
      network_security_groups = {
        "management" = {
          name = "mgmt-nsg"
          rules = {
            vmseries_mgmt_allow_inbound = {
              priority                   = 100
              direction                  = "Inbound"
              access                     = "Allow"
              protocol                   = "Tcp"
              source_address_prefixes    = [local.panorama_ip]
              source_port_range          = "*"
              destination_address_prefix = cidrsubnet(local.vnet_cidr, 2, 3)
              destination_port_ranges    = ["22", "443"]
            }
          }
        }
        "public" = {
          name = "public-nsg"
        }
      }
      route_tables = {
        "management" = {
          name = "mgmt-rt"
          routes = {
            "private_blackhole" = {
              address_prefix = cidrsubnet(local.vnet_cidr, 4, 9)
              next_hop_type  = "None"
            }
            "public_blackhole" = {
              address_prefix = cidrsubnet(local.vnet_cidr, 4, 8)
              next_hop_type  = "None"
            }
          }
        }
        "private" = {
          name = "private-rt"
          routes = {
            "default" = {
              address_prefix         = "0.0.0.0/0"
              next_hop_type          = "VirtualAppliance"
              next_hop_in_ip_address = cidrhost(cidrsubnet(local.vnet_cidr, 4, 9), 5)
            }
            "mgmt_blackhole" = {
              address_prefix = cidrsubnet(local.vnet_cidr, 4, 10)
              next_hop_type  = "None"
            }
            "public_blackhole" = {
              address_prefix = cidrsubnet(local.vnet_cidr, 4, 8)
              next_hop_type  = "None"
            }
          }
        }
        "public" = {
          name = "public-rt"
          routes = {
            "mgmt_blackhole" = {
              address_prefix = cidrsubnet(local.vnet_cidr, 4, 10)
              next_hop_type  = "None"
            }
            "private_blackhole" = {
              address_prefix = cidrsubnet(local.vnet_cidr, 4, 9)
              next_hop_type  = "None"
            }
          }
        }
      }
      subnets = {
        "management" = {
          name                            = "mgmt-snet"
          address_prefixes                = [cidrsubnet(local.vnet_cidr, 4, 10)]
          network_security_group          = "management"
          route_table                     = "management"
          enable_storage_service_endpoint = true
        }
        "private" = {
          name             = "private-snet"
          address_prefixes = [cidrsubnet(local.vnet_cidr, 4, 9)]
          route_table      = "private"
        }
        "public" = {
          name                   = "public-snet"
          address_prefixes       = [cidrsubnet(local.vnet_cidr, 4, 8)]
          network_security_group = "public"
          route_table            = "public"
        }
        "appgw" = {
          name             = "appgw-snet"
          address_prefixes = [cidrsubnet(local.vnet_cidr, 1, 0)]
        }
      }
    }
  }

  # --- LOAD BALANCING PART --- #
  load_balancers = {
    "public" = {
      name                              = "${local.env_name}-${local.app_name}${local.location_shortname}-lbe"
      nsg_vnet_key                      = "secure_spoke"
      nsg_key                           = "public"
      network_security_allow_source_ips = [] # Put your own public IP address here  <-- TODO to be adjusted by the customer
      avzones                           = ["1", "2", "3"]
      frontend_ips = {
        "palo-lb-app1" = {
          create_public_ip = true
          in_rules = {
            "balanceHttp" = {
              protocol = "Tcp"
              port     = 80
            }
          }
        }
      }
    }
    "private" = {
      name    = "${local.env_name}-${local.app_name}${local.location_shortname}-lbi"
      avzones = ["1", "2", "3"]
      frontend_ips = {
        "ha-ports" = {
          vnet_key           = "secure_spoke"
          subnet_key         = "private"
          private_ip_address = cidrhost(local.vnets["secure_spoke"].subnets["private"].address_prefixes[0], 5)
          in_rules = {
            HA_PORTS = {
              port     = 0
              protocol = "All"
            }
          }
        }
      }
    }
  }

  files = {
    "files/bootstrap.xml" = "config/bootstrap.xml"
  }

  # # --- VMSERIES PART --- #
  vmseries_version = "11.2.5"
  vmseries_vm_size = "Standard_D8_v4"
  vmseries = {
    "fw-1" = {
      name              = "${local.env_name}-${local.app_name}${local.location_shortname}-vm-01"
      bootstrap_options = "type=dhcp-client"
      vnet_key          = "secure_spoke"
      avzone            = 1
      interfaces = [
        {
          name       = "mgmt"
          subnet_key = "management"
          create_pip = true
        },
        {
          name              = "private"
          subnet_key        = "private"
          load_balancer_key = "private"
        },
        {
          name              = "public"
          subnet_key        = "public"
          load_balancer_key = "public"
          create_pip        = true
        }
      ]
    }
    "fw-2" = {
      name              = "${local.env_name}-${local.app_name}${local.location_shortname}-vm-02"
      bootstrap_options = "type=dhcp-client"
      vnet_key          = "secure_spoke"
      avzone            = 2
      interfaces = [
        {
          name       = "mgmt"
          subnet_key = "management"
          create_pip = true
        },
        {
          name              = "private"
          subnet_key        = "private"
          load_balancer_key = "private"
        },
        {
          name              = "public"
          subnet_key        = "public"
          load_balancer_key = "public"
          create_pip        = true
        }
      ]
    }
  }


  # # --- APPLICATION GATEWAYs --- #
  appgws = {
    "public" = {
      name                     = "${local.env_name}-${local.app_name}${local.location_shortname}-agw"
      vnet_key                 = "secure_spoke"
      subnet_key               = "appgw"
      zones                    = ["1", "2", "3"]
      capacity                 = 2
      vmseries_public_nic_name = "public"
      rules = {
        "minimum" = {
          priority = 1
          listener = {
            port = 80
          }
          rewrite_sets = {
            "xff-strip-port" = {
              sequence = 100
              request_headers = {
                "X-Forwarded-For" = "{var_add_x_forwarded_for_proxy}"
              }
            }
          }
        }
      }
    }
  }
}