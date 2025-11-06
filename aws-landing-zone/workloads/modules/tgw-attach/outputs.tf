output "tgw_attachment_id" {
  value = aws_ec2_transit_gateway_vpc_attachment.spoke.id
}

output "tgw_attachment_arn" {
  value = aws_ec2_transit_gateway_vpc_attachment.spoke.arn
}