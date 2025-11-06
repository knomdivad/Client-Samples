resource "aws_guardduty_organization_admin_account" "guardduty" {
  admin_account_id = var.accounts.audit
}

resource "aws_guardduty_detector" "detector" {
  provider   = aws.audit
  depends_on = [aws_guardduty_organization_admin_account.guardduty]

  enable = var.services.guard_duty.enabled
}

resource "aws_guardduty_organization_configuration" "config" {
  provider   = aws.audit
  depends_on = [aws_guardduty_organization_admin_account.guardduty]

  auto_enable_organization_members = "ALL"
  detector_id                      = aws_guardduty_detector.detector.id
}

resource "aws_guardduty_organization_configuration_feature" "features" {
  provider   = aws.audit
  depends_on = [aws_guardduty_organization_admin_account.guardduty]

  for_each = toset([
    "S3_DATA_EVENTS",
    "EKS_AUDIT_LOGS",
    # "EBS_MALWARE_PROTECTION",
    "RDS_LOGIN_EVENTS",
    "LAMBDA_NETWORK_LOGS",
    # "RUNTIME_MONITORING",
    # "EKS_RUNTIME_MONITORING", # Can only use this or RUNTIME_MONITORING at once
  ])

  detector_id = aws_guardduty_detector.detector.id

  name        = each.value
  auto_enable = "ALL"
}
