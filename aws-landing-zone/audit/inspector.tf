resource "aws_inspector2_delegated_admin_account" "inspector" {
  account_id = var.accounts.audit
}

resource "aws_inspector2_enabler" "inspector" {
  count      = var.services.inspector.enabled ? 1 : 0
  provider   = aws.audit
  depends_on = [aws_inspector2_delegated_admin_account.inspector]

  account_ids    = [var.accounts.audit]
  resource_types = ["ECR", "EC2", "LAMBDA", "LAMBDA_CODE"]
}

resource "aws_inspector2_organization_configuration" "inspector" {
  count      = var.services.inspector.enabled ? 1 : 0
  provider   = aws.audit
  depends_on = [aws_inspector2_enabler.inspector]

  auto_enable {
    ec2         = true
    ecr         = true
    lambda      = true
    lambda_code = true
  }
}
