output "transit_gateway_id" {
  description = "The ID of the Transit Gateway"
  value       = aws_ec2_transit_gateway.tgw-main.id   
  
}

output "association_default_route_table_id" {
  description = "ID of the default association route table"
value       = aws_ec2_transit_gateway.tgw-main.association_default_route_table_id
}

output "propagation_default_route_table_id" {
  description = "ID of the default propagation route table"
  value = aws_ec2_transit_gateway.tgw-main.propagation_default_route_table_id
}