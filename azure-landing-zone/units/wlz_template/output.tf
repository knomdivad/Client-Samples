output "env_config" {
  description = "Environment configuration"
  value       = local.env_config
}

output "tags" {
  description = "Environment tags"
  value       = local.env_tags
}

output "subnet_info" {
  description = "List of all subnet names and CIDR blocks"
  value = [
    for s in azurerm_subnet.snet : {
      name       = s.name
      address_prefix = s.address_prefixes
    }
  ]
}