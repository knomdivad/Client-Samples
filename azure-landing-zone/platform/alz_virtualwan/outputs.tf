output "vhub" {
  value       = module.avm-ptn-virtualwan.virtual_hub_resource_ids
}

output "vwan_full" {
  value       = module.avm-ptn-virtualwan.resource
}

# output "er_ciruit_service_key" {
#   value       = nonsensitive(azurerm_express_route_circuit.ercircuit.service_key)
# }

output "vwan_config" {
  value = local.vwan_config
}

