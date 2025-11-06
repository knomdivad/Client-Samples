resource "aws_servicecatalog_provisioned_product" "account" {
  name                       = var.account_name
  product_id                 = var.account_product_id
  provisioning_artifact_name = var.account_provisioning_artifact_name

  provisioning_parameters {
    key   = "AccountEmail"
    value = var.account_email
  }

  provisioning_parameters {
    key   = "AccountName"
    value = var.account_name
  }

  provisioning_parameters {
    key   = "ManagedOrganizationalUnit"
    value = var.OU_id
  }

  provisioning_parameters {
    key   = "SSOUserEmail"
    value = var.admin_user_email
  }

  provisioning_parameters {
    key   = "SSOUserFirstName"
    value = var.admin_user_first_name
  }

  provisioning_parameters {
    key   = "SSOUserLastName"
    value = var.admin_user_last_name
  }

  lifecycle {
    ignore_changes = [tags, tags_all]
  }
}
