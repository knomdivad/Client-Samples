output "admin_user" {
  description = "Admin username"
  value       = "adminuser"
}

output "vng_psk" {
  description = "Preshared Key for VNG connections to Datacenter"
  value       = random_password.vng-psk.result
  sensitive   = true
}