resource "aws_s3_bucket" "audit_manager" {
  provider = aws.audit

  bucket_prefix = "${var.bucket_prefix}audit-manager"
}

resource "aws_s3_bucket" "storage_lens" {
  provider = aws.audit

  bucket_prefix = "${var.bucket_prefix}storage-lens"
}
