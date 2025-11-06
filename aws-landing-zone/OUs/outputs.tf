output "root_OUs" {
  value = aws_organizations_organizational_unit.OUs
}

output "workloads_OUs" {
  value = aws_organizations_organizational_unit.workloads
}

output "platform_OUs" {
  value = aws_organizations_organizational_unit.platforms
}

