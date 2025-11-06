locals {
  OUs = concat(var.additional_root_OUs, [var.workloads_OU_name], [var.platform_OU_name])
}

resource "aws_organizations_organizational_unit" "OUs" {
  for_each = toset(local.OUs)

  name      = each.key
  parent_id = var.parent_organization.roots[0].id
}

resource "aws_organizations_organizational_unit" "workloads" {
  for_each = var.workload_environments

  name      = each.key
  parent_id = aws_organizations_organizational_unit.OUs[var.workloads_OU_name].id
}


resource "aws_organizations_organizational_unit" "platforms" {
  for_each = toset(var.platform_OUs)

  name      = each.key
  parent_id = aws_organizations_organizational_unit.OUs[var.platform_OU_name].id
}

