resource "aws_fms_admin_account" "fms" {
  provider = aws.us-east-1

  account_id = var.accounts.audit
}
