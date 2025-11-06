#terraform {
 # backend "s3" {}
#}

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
# Core VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.tags, {
    Name = "${var.environment}-vpc"
  })
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = merge(local.tags, { Name = "${var.environment}-igw" })
}

# Subnets
resource "aws_subnet" "nat" {
  for_each                = toset(var.nat_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = element(var.azs, index(var.nat_cidrs, each.value))
  map_public_ip_on_launch = true
  tags                    = merge(local.tags, {Name = "${var.environment}-nat-${element(var.azs, index(var.nat_cidrs, each.value))}" })
}

resource "aws_subnet" "compute" {
  for_each          = toset(var.compute_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = element(var.azs, index(var.compute_cidrs, each.value))
  tags              = merge(local.tags, {Name = "${var.environment}-compute-${element(var.azs, index(var.compute_cidrs, each.value))}" })
}

resource "aws_subnet" "data" {
  for_each          = toset(var.data_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = element(var.azs, index(var.data_cidrs, each.value))
  tags              = merge(local.tags, {Name = "${var.environment}-data-${element(var.azs, index(var.data_cidrs, each.value))}" })
}

resource "aws_subnet" "endpoints" {
  for_each          = toset(var.endpoints_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = element(var.azs, index(var.endpoints_cidrs, each.value))
  tags              = merge(local.tags, {Name = "${var.environment}-endpoints-${element(var.azs, index(var.endpoints_cidrs, each.value))}" })
}

resource "aws_subnet" "reserved" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.reserved_cidr
  availability_zone = element(var.azs, 0)
  tags              = merge(local.tags, { Name = "${var.environment}-reserved-${element(var.azs, 0)}" })
}

# NAT Gateways
resource "aws_eip" "nat" {
  for_each = aws_subnet.nat
  tags     = merge(local.tags, { Name = "${var.environment}-nat-eip-${each.key}" })
}

resource "aws_nat_gateway" "natgw" {
  for_each     = aws_subnet.nat
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = each.value.id
  tags          = merge(local.tags, { Name = "${var.environment}-natgw-${each.key}" })
  depends_on    = [aws_eip.nat]
}

# Public Route Table (for NAT subnets)
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags   = merge(local.tags, { Name = "${var.environment}-public-rt" })
}

resource "aws_route" "public_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "nat_assoc" {
  for_each       = aws_subnet.nat
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# Shared Compute Route Table (used by all compute subnets across AZs)
resource "aws_route_table" "compute" {
  vpc_id = aws_vpc.main.id
  tags   = merge(local.tags, { 
    Name = "${var.environment}-compute-rt"
    Tier = "compute"
  })
}

# Route to NAT Gateway for compute subnets
resource "aws_route" "compute_to_nat" {
  route_table_id         = aws_route_table.compute.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = values(aws_nat_gateway.natgw)[0].id
}

# Transit Gateway route for compute (conditional)
resource "aws_route" "compute_to_tgw" {
  count                  = var.enable_tgw_routing && var.transit_gateway_id != "" ? 1 : 0
  route_table_id         = aws_route_table.compute.id
  destination_cidr_block = var.tgw_destination_cidr  # e.g., "10.0.0.0/8" or your on-prem CIDR
  transit_gateway_id     = var.transit_gateway_id
}

# Associate all compute subnets with the shared compute route table
resource "aws_route_table_association" "compute_assoc" {
  for_each       = aws_subnet.compute
  subnet_id      = each.value.id
  route_table_id = aws_route_table.compute.id
}

# Shared Data Route Table (used by all data subnets across AZs)
resource "aws_route_table" "data" {
  vpc_id = aws_vpc.main.id
  tags   = merge(local.tags, { 
    Name = "${var.environment}-data-rt"
    Tier = "data"
  })
}

# Optional NAT route for data subnets (if they need internet access)
resource "aws_route" "data_to_nat" {
  count                  = var.allow_data_internet ? 1 : 0
  route_table_id         = aws_route_table.data.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = values(aws_nat_gateway.natgw)[0].id
}

# Transit Gateway route for data (conditional)
resource "aws_route" "data_to_tgw" {
  count                  = var.enable_tgw_routing && var.transit_gateway_id != "" ? 1 : 0
  route_table_id         = aws_route_table.data.id
  destination_cidr_block = var.tgw_destination_cidr
  transit_gateway_id     = var.transit_gateway_id
}

# Associate all data subnets with the shared data route table
resource "aws_route_table_association" "data_assoc" {
  for_each       = aws_subnet.data
  subnet_id      = each.value.id
  route_table_id = aws_route_table.data.id
}
#Create IAM role / policy for Flow Logs:
resource "aws_iam_role" "flow_log_role" {
  name = "${var.environment}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "vpc-flow-logs.amazonaws.com"
      }
    }]
  })
}


resource "aws_iam_role_policy" "flow_log_policy" {
  role = aws_iam_role.flow_log_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}


# This will either create new or adopt existing log group from import
resource "aws_cloudwatch_log_group" "vpc_flow" {
  name              = "/aws/vpc-flow/${var.environment}"
  retention_in_days = var.flow_log_retention_days
  #kms_key_id        = var.kms_key_id
  
  skip_destroy = true
  
  tags              = local.tags


  lifecycle {
    prevent_destroy = false
    
    # Ignore changes if the log group was modified outside Terraform
    ignore_changes = [
      retention_in_days
    ]
  }
}

resource "aws_flow_log" "vpc" {
  log_destination      = aws_cloudwatch_log_group.vpc_flow.arn
  log_destination_type = "cloud-watch-logs"
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  iam_role_arn         = aws_iam_role.flow_log_role.arn
  tags                 = local.tags
}