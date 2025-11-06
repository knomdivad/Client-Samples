resource "aws_ram_resource_share" "tgw-main" {
  provider = aws.us-west-2

  name                      = "company-prd-tgw-ram-uw2"
  allow_external_principals = false

}

resource "aws_ram_resource_association" "tgw-main" {
  provider = aws.us-west-2

  resource_arn       = aws_ec2_transit_gateway.tgw-main.arn
  resource_share_arn = aws_ram_resource_share.tgw-main.id
}

resource "aws_ram_principal_association" "tgw-main" {
  provider = aws.us-west-2
  for_each = toset(var.ram_principals)

  principal          = each.value
  resource_share_arn = aws_ram_resource_share.tgw-main.arn
}

resource "aws_ram_resource_share" "tgw-secondary" {
  provider = aws.us-east-1

  name                      = "company-prd-tgw-ram-ue1"
  allow_external_principals = false

}

resource "aws_ram_resource_association" "tgw-secondary" {
  provider = aws.us-east-1

  resource_arn       = aws_ec2_transit_gateway.tgw-secondary.arn
  resource_share_arn = aws_ram_resource_share.tgw-secondary.id
}

resource "aws_ram_principal_association" "tgw-secondary" {
  provider = aws.us-east-1
  for_each = toset(var.ram_principals)

  principal          = each.value
  resource_share_arn = aws_ram_resource_share.tgw-secondary.arn
}
