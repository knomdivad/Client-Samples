resource "aws_cloudtrail_organization_delegated_admin_account" "audit" {
  account_id = var.accounts.audit
}
