module "tgw_account" {
  source = "./account"

  account_name                       = "prd-company-tgw-acct"
  account_product_id                 = var.account_product_id
  account_provisioning_artifact_name = "AWS Control Tower Account Factory"
  account_email                      = "aws_infra_connection_account@company.com"
  OU_id                              = "${var.connectivity_OU_name} (${module.OU.root_OUs[var.connectivity_OU_name].id})"
  admin_user_email                   = "first.last@company.com"
  admin_user_first_name              = "First"
  admin_user_last_name               = "Last"

}

module "tgw" {
  source         = "./tgw"
  ram_principals = [aws_organizations_organization.organization.arn]

  providers = {
    aws.us-west-2 = aws.tgw-us-west-2
    aws.us-east-1 = aws.tgw-us-east-1
  }
}
