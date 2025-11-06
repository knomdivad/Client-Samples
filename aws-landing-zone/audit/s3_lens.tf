resource "aws_organizations_delegated_administrator" "s3_lens" {
  account_id        = var.accounts.audit
  service_principal = "storage-lens.s3.amazonaws.com"
}

resource "aws_s3control_storage_lens_configuration" "main_lens" {
  provider = aws.audit

  config_id = "main-lens"

  storage_lens_configuration {
    enabled = true

    aws_org {
      arn = var.organization.arn
    }

    account_level {
      activity_metrics {
        enabled = true
      }

      bucket_level {
        activity_metrics {
          enabled = true
        }
      }
    }

    data_export {
      cloud_watch_metrics {
        enabled = true
      }

      s3_bucket_destination {
        account_id            = var.accounts.audit
        arn                   = aws_s3_bucket.storage_lens.arn
        format                = "CSV"
        output_schema_version = "V_1"

        prefix = "main-lens"
      }
    }
  }
}
