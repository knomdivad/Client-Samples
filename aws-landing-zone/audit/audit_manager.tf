resource "aws_auditmanager_account_registration" "registration" {
  delegated_admin_account = var.accounts.audit
  deregister_on_destroy   = true
}
/*
resource "aws_auditmanager_assessment" "aws_best_practices" {
  provider = aws.audit

  name = "AWS Best practices"

  assessment_reports_destination {
    destination      = "s3://${aws_s3_bucket.audit_manager.id}"
    destination_type = "S3"
  }

  framework_id = data.aws_auditmanager_framework.aws_best_practices.id

  roles {
    role_arn  = "arn:aws:iam::${var.accounts.audit}:role/aws-controltower-AuditAdministratorRole"
    role_type = "PROCESS_OWNER"
  }
  scope {
    aws_accounts {
      id = "333333333333"
    }

    aws_services {
      service_name = "S3"
    }
  }


}


data "aws_auditmanager_framework" "aws_best_practices" {
  provider = aws.audit

  name           = "AWS Operational Best Practices"
  framework_type = "Standard"
}
*/
