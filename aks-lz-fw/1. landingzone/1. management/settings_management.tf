# Configure custom management resources settings
locals {
  configure_management_resources = {
    settings = {
      ama = {
        enable_uami = true
        }
      log_analytics = {
        enabled = true
        config = {
          # Set a custom number of days to retain logs
          retention_in_days = var.log_retention_in_days
          enable_monitoring_for_vm = true
          enable_monitoring_for_vmss = true
        }
      }
      security_center = {
        config = {
          # Configure a valid security contact email address
          email_security_contact = var.email_security_contact
        }
      }
    }
    # Set the default location
    location = var.primary_location
    # Create a custom tags input
    tags = var.management_resources_tags
  }
}
