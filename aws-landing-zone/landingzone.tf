resource "aws_organizations_organization" "organization" {
  aws_service_access_principals = [
    "auditmanager.amazonaws.com",
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "controltower.amazonaws.com",
    "detective.amazonaws.com",
    "fms.amazonaws.com",
    "guardduty.amazonaws.com",
    "inspector2.amazonaws.com",
    "macie.amazonaws.com",
    "securityhub.amazonaws.com",
    "sso.amazonaws.com",
    "storage-lens.s3.amazonaws.com",
    "ram.amazonaws.com"
  ]
  enabled_policy_types = [
    "RESOURCE_CONTROL_POLICY",
    "SERVICE_CONTROL_POLICY",
  ]
  feature_set = "ALL"
}

resource "aws_ram_sharing_with_organization" "organization" {}


module "OU" {
  source = "./OUs"

  parent_organization = aws_organizations_organization.organization

  additional_root_OUs   = ["Sandbox", var.connectivity_OU_name]
  platform_OU_name      = var.platform_OU_name
  platform_OUs          = ["Identity", "Management"]
  workload_environments = ["Shared", "Small", var.large_workload_OU_name]
  workloads_OU_name     = var.workload_OU_name
}
