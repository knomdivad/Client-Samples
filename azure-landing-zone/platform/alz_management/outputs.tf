output "log_analytics_workspace" {
  description = "Log Analytics Workspace"
  value       = module.alz_management.log_analytics_workspace
}

output "network_configuration" {
  description = "Environment Network Configuration"
  value       = local.env_network_config
}