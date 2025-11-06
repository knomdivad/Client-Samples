/*
module "AFT_account" {
  source = "./account"

  account_name                       = "prd-company-aft-acct"
  account_product_id                 = var.account_product_id
  account_provisioning_artifact_name = "AWS Control Tower Account Factory"
  account_email                      = "first.last+lzaft@company.com"
  OU_id                              = "${var.platform_OU_name} (${module.OU.root_OUs[var.platform_OU_name].id})"
  admin_user_email                   = "first.last@company.com"
  admin_user_first_name              = "First"
  admin_user_last_name               = "Last"

}


module "AFT" {
  source = "github.com/aws-ia/terraform-aws-control_tower_account_factory?ref=00000000000000000000000000000000000000000"

  aft_feature_delete_default_vpcs_enabled = true

  aft_management_account_id = module.AFT_account.account_id
  audit_account_id          = var.accounts.audit
  ct_management_account_id  = var.accounts.management
  log_archive_account_id    = var.accounts.log_archive

  ct_home_region              = var.region
  tf_backend_secondary_region = var.secondary_region

  vcs_provider = "github"

  account_customizations_repo_name              = "knomdivad-comp/aft-account-customizations"
  account_provisioning_customizations_repo_name = "knomdivad-comp/aft-account-provisioning-customizations"
  account_request_repo_name                     = "knomdivad-comp/aft-account-request"
  global_customizations_repo_name               = "knomdivad-comp/aft-global-customizations"
}
*/

