output "combined_private_link_private_dns_zones_replaced_with_vnets_to_link" {
  description = "The final map of private link private DNS zones to link to virtual networks including the region name replacements as required."
  value       = module.avm-pvtlink.combined_private_link_private_dns_zones_replaced_with_vnets_to_link
}

output "private_dns_zone_resource_ids" {
  description = "The map of private DNS zones to resource ids."
  value       = module.avm-pvtlink.private_dns_zone_resource_ids
}

output "resource_group_resource_id" {
  description = "The resource ID of the resource group that the Private DNS Zones are deployed into."
  value       = module.avm-pvtlink.resource_group_resource_id
}