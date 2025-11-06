output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "nat_subnet_ids" {
  description = "List of NAT subnet IDs"
  value       = [for s in aws_subnet.nat : s.id]
}

output "compute_subnet_ids" {
  description = "List of compute subnet IDs"
  value       = [for s in aws_subnet.compute : s.id]
}

output "data_subnet_ids" {
  description = "List of data subnet IDs"
  value       = [for s in aws_subnet.data : s.id]
}

output "endpoint_subnet_ids" {
  description = "List of endpoint subnet IDs"
  value       = [for s in aws_subnet.endpoints : s.id]
}

output "reserved_subnet_id" {
  description = "Reserved subnet ID"
  value       = aws_subnet.reserved.id
}

output "public_route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.public.id
}

output "compute_route_table_ids" {
  description = "Compute route table IDs"
  value       = [aws_route_table.compute.id]
}

output "data_route_table_ids" {
  description = "Data route table IDs"
  value       = [aws_route_table.data.id]
}

output "nat_gateway_ids" {
  description = "List of NAT Gateway IDs"
  value       = [for n in aws_nat_gateway.natgw : n.id]
}

output "flow_log_group_name" {
  description = "Name of the VPC flow log group"
  value       = aws_cloudwatch_log_group.vpc_flow.name
}

output "flow_log_arn" {
  description = "ARN of the VPC flow log"
  value       = aws_flow_log.vpc.arn
}


output "tags" {
  description = "Consolidated map of all tags applied to VPC resources (used for dynamic tag propagation)."
  value       = local.tags
}