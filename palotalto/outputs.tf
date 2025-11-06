output "password" {
  description = "Initial administrative password to use for VM-Series."
  value       = random_password.pwd.result
  sensitive   = true
}
