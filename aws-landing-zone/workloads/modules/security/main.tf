locals {
  tags = merge(
    var.base_tags,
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

resource "aws_security_group" "application" {
  name        = "${var.environment}-app-sg"
  description = "Allow Databricks and Glue outbound/inbound as required"
  vpc_id      = var.vpc_id
  tags        = merge(local.tags, { Name = "${var.environment}-app-sg" })
}

resource "aws_security_group_rule" "allow_databricks" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = var.databricks_allowed_cidrs
  security_group_id = aws_security_group.application.id
  description       = "Allow HTTPS to Databricks"
}

resource "aws_security_group_rule" "allow_glue" {
  type              = "ingress"
  from_port         = 8888
  to_port           = 8888
  protocol          = "tcp"
  cidr_blocks       = var.glue_allowed_cidrs
  security_group_id = aws_security_group.application.id
  description       = "Allow Glue jobs"
}
