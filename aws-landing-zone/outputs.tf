output "transit_gateway_id" {
  description = "The ID of the Transit Gateway"
  value       = module.tgw.transit_gateway_id
}

output "association_default_route_table_id" {
  description = "ID of the default association route table"
  value       = module.tgw.association_default_route_table_id
  
}

output "propagation_default_route_table_id" {
  description = "ID of the default propagation route table"
  value = module.tgw.propagation_default_route_table_id
  
}
