output "asapassword" {
  description = "Initial administrative password to use for ASA."
  value       = random_password.asapassword.result
  sensitive   = true
}