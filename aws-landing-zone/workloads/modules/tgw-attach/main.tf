locals {
  tags = merge(
    {
      "Environment"  = var.environment
      "Owner"        = var.account_name
      "Cost_Center"  = var.cost_center
      "Application"  = var.application_name
      "BusinessUnit" = var.business_unit
      "ManagedBy"    = "Terraform"
    },
    var.additional_tags
  )
}

data "terraform_remote_state" "tgw" {
  backend = "s3"

  config = {
    bucket = var.remote_state_bucket
    key    = var.remote_state_key
    region = var.remote_state_region
  }
}


# AWS Provider - explicit provider blocks to assume role into datalake account
provider "aws" {
 region = var.region 
  assume_role {
    role_arn = var.datalake_role_arn
  }
}

# Validate subnet IDs exist
data "aws_subnet" "validate" {
  for_each = toset(var.subnet_ids)
  id       = each.value
   provider = aws
}
resource "aws_ec2_transit_gateway_vpc_attachment" "spoke" {
  subnet_ids         = var.subnet_ids
  #region = var.region
  transit_gateway_id = data.terraform_remote_state.tgw.outputs.transit_gateway_id
  #transit_gateway_default_route_table_association = data.terraform_remote_state.tgw.outputs.association_default_route_table_id
  #transit_gateway_default_route_table_propagation = data.terraform_remote_state.tgw.outputs.propagation_default_route_table_id
  vpc_id             = var.vpc_id
  depends_on = [data.aws_subnet.validate]
  tags = merge(
    local.tags,
    {
      Name = "${var.environment}-tgw-attachment"
    }
  )
}

