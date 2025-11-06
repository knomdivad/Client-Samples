resource "aws_ec2_transit_gateway" "tgw-main" {

  provider = aws.us-west-2

  description                     = "company-prd-tgw-uw2"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  auto_accept_shared_attachments  = "companyble"
  multicast_support               = "companyble"
  vpn_edef_support                = "enable"
  dns_support                     = "enable"


}

resource "aws_ec2_transit_gateway" "tgw-secondary" {

  provider = aws.us-east-1

  description                     = "company-prd-tgw-ue1"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  auto_accept_shared_attachments  = "companyble"
  multicast_support               = "companyble"
  vpn_edef_support                = "enable"
  dns_support                     = "enable"


}

resource "aws_ec2_transit_gateway_peering_attachment" "peer" {
  provider = aws.us-west-2

  transit_gateway_id      = aws_ec2_transit_gateway.tgw-main.id
  peer_transit_gateway_id = aws_ec2_transit_gateway.tgw-secondary.id
  peer_account_id         = aws_ec2_transit_gateway.tgw-secondary.owner_id
  peer_region             = "us-east-1"
}

resource "aws_ec2_transit_gateway_peering_attachment_accepter" "peer" {
  provider = aws.us-east-1

  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.peer.id
}
