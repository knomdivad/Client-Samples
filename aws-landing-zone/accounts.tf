# ABC Datalake

resource "aws_organizations_organizational_unit" "company-wlz-abc-ou" {

  name      = "company-wlz-abc-ou"
  parent_id = module.OU.workloads_OUs[var.large_workload_OU_name].id
}

resource "aws_organizations_organizational_unit" "company-wlz-abc-lower-ou" {

  name      = "company-wlz-abc-lower-ou"
  parent_id = aws_organizations_organizational_unit.company-wlz-abc-ou.id
}


module "datalake_dev" {
  source = "./account"

  account_name          = "dev-company-abc-datalake-acct"
  account_product_id    = var.account_product_id
  account_email         = "aws_abc_dev@company.com"
  OU_id                 = "${aws_organizations_organizational_unit.company-wlz-abc-lower-ou.name} (${aws_organizations_organizational_unit.company-wlz-abc-lower-ou.id})"
  admin_user_email      = "first.last@company.com"
  admin_user_first_name = "First"
  admin_user_last_name  = "Last"

}
