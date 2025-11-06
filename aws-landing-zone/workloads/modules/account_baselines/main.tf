locals {
  tags = merge(
    {
      "Environment"  = var.environment 
      "Owner"        = var.account_name
      "Cost_Center"  = var.cost_center
      "Application"  = var.application_name
      "BusinessUnit" = var.business_unit
      "ManagedBy"    = "Terraform"
    },
    var.additional_tags
  )
}



# set up the AWS Backup

# Create IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "${var.environment}-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}


# Attach Policy to IAM Role

resource "aws_iam_role_policy" "backup_selection_policy" {
  name = "${var.environment}-backup-role-policy"
  role = aws_iam_role.backup_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "backup:StartBackupJob",
          "backup:CreateBackupSelection",
          "backup:ListBackupVaults",
          "ec2:DescribeVolumes",
          "rds:DescribeDBInstances",
          "efs:DescribeFileSystems",
          "storagegateway:ListGateways"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_key" "backup_key" {
  description             = "KMS key for backup vault"
  
  deletion_window_in_days = 30
  enable_key_rotation     = true
   tags = merge(local.tags, {
    Name = "${var.environment}-backup-key"
  })
}

resource "aws_kms_alias" "backup_key_alias" {
  name          = "alias/${var.environment}-backup-key"
  target_key_id = aws_kms_key.backup_key.id
}

resource "aws_backup_vault" "backup_vault" {
  name        = "${var.environment}-backup-vault"
  kms_key_arn = aws_kms_key.backup_key.arn 
  tags        = local.tags
}

resource "aws_backup_plan" "backup_plan" {
  name = "${var.environment}-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 5 ? * * *)" # daily at 5am UTC
    lifecycle {
      delete_after = 30
    }
  }

  tags = local.tags
}

resource "aws_backup_selection" "backup_selection" {
  name         = "${var.environment}-backup-selection"
  iam_role_arn = aws_iam_role.backup_role.arn
  plan_id      = aws_backup_plan.backup_plan.id

  resources = [
    "arn:aws:ec2:${var.region}:${var.account_id}:volume/*",
    "arn:aws:rds:${var.region}:${var.account_id}:db:*",
    "arn:aws:storagegateway:${var.region}:${var.account_id}:gateway/*"
  ]
}


# set up the CloudTrail

locals {
  use_existing_bucket = var.cloudtrail_bucket != ""
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "cloudtrail" {
  count         = local.use_existing_bucket ? 0 : 1
  bucket        = "${var.environment}-cloudtrail-logs-${random_id.bucket_suffix.hex}"
  force_destroy = false
  tags = merge(var.additional_tags, { Name = "${var.environment}-cloudtrail-logs" })
}

locals {
  bucket_name = local.use_existing_bucket ? var.cloudtrail_bucket : aws_s3_bucket.cloudtrail[0].bucket
}

resource "aws_s3_bucket_policy" "cloudtrail" {
  bucket = local.bucket_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = "arn:aws:s3:::${local.bucket_name}"
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "arn:aws:s3:::${local.bucket_name}/AWSLogs/${var.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}


# -----------------------------------------------------------
# IAM Role for CloudTrail to write to CloudWatch Logs
# -----------------------------------------------------------
resource "aws_iam_role" "cloudtrail_role" {
  name = "${var.environment}-cloudtrail-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "cloudtrail_policy" {
  name = "${var.environment}-cloudtrail-policy"
  role = aws_iam_role.cloudtrail_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "${aws_cloudwatch_log_group.application.arn}:*"
      }
    ]
  })
}

# -----------------------------------------------------------
# CloudWatch Log Group for Audit
# -----------------------------------------------------------
resource "aws_cloudwatch_log_group" "application" {
  name              = "/aws/${var.environment}/application"
  retention_in_days = 365
  tags              = local.tags
}

# -----------------------------------------------------------
# CloudTrail resource
# -----------------------------------------------------------
resource "aws_cloudtrail" "main" {
  name                          = "${var.environment}-cloudtrail"
  s3_bucket_name                = local.bucket_name
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true

  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.application.arn}:*"
  cloud_watch_logs_role_arn  = aws_iam_role.cloudtrail_role.arn
  depends_on = [
    aws_cloudwatch_log_group.application,
    aws_iam_role.cloudtrail_role,
    aws_iam_role_policy.cloudtrail_policy
  ]
}