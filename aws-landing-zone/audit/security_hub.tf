resource "aws_securityhub_organization_admin_account" "securityhub" {
  admin_account_id = var.accounts.audit
}

resource "aws_securityhub_finding_aggregator" "aggregator" {
  provider   = aws.audit
  depends_on = [aws_securityhub_organization_admin_account.securityhub]

  linking_mode = "ALL_REGIONS"
}

resource "aws_securityhub_organization_configuration" "config" {
  provider   = aws.audit
  depends_on = [aws_securityhub_finding_aggregator.aggregator]

  auto_enable           = false
  auto_enable_standards = "NONE"
  organization_configuration {
    configuration_type = "CENTRAL"
  }
}

resource "aws_securityhub_configuration_policy" "standards" {
  provider   = aws.audit
  depends_on = [aws_securityhub_organization_configuration.config]

  name        = "AWS Standards"
  description = ""

  configuration_policy {
    service_enabled = true
    enabled_standard_arns = [
      "arn:aws:securityhub:us-west-2::standards/aws-foundational-security-best-practices/v/1.0.0",
    ]
    security_controls_configuration {
      companybled_control_identifiers = []
    }
  }
}

resource "aws_securityhub_configuration_policy_association" "root_OU" {
  provider = aws.audit

  target_id = var.root_OU
  policy_id = aws_securityhub_configuration_policy.standards.id
}
