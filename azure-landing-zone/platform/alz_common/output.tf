output "deployment" {
  value = var.deployment
}

output "env_config" {
  value = local.env_config
}

output "network_config"{
  value = local.network_config
}

output "cidr_map" {
  value = var.cidr_map
}
output "tags" {
  value = local.default_tags
}

output "subscription_placement" {
  value = var.subscription_placement
}