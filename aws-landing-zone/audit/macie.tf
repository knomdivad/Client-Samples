resource "aws_macie2_organization_admin_account" "macie" {
  admin_account_id = var.accounts.audit
}

resource "aws_macie2_organization_configuration" "config" {
  count    = var.services.macie.enabled ? 1 : 0
  provider = aws.audit

  auto_enable = true
}
