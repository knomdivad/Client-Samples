
output "backup_vault_arn" {
  value = aws_backup_vault.backup_vault.arn
}

output "backup_plan_name" {
  value = aws_backup_plan.backup_plan.name
}

output "cloudtrail_bucket_name" {
  description = "The CloudTrail S3 bucket used by the account baseline"
  value       = local.bucket_name
}

output "tags" {
  value = local.tags
}