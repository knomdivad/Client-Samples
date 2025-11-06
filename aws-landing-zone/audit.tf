module "audit" {
  source = "./audit"

  accounts     = var.accounts
  services     = var.services
  root_OU      = aws_organizations_organization.organization.roots.0.id
  organization = aws_organizations_organization.organization
  region       = var.region

  providers = {
    aws           = aws
    aws.audit     = aws.audit
    aws.us-east-1 = aws.us-east-1
  }
}
