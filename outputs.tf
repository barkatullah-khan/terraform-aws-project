output "aws_region" {
  value = var.aws_region
}

output "s3_bucket_name" {
  value = aws_s3_bucket.assets.id
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.assets.domain_name
}

output "cloudfront_url" {
  value = "https://${aws_cloudfront_distribution.assets.domain_name}"
}

output "efs_file_system_id" {
  value = aws_efs_file_system.shared.id
}

output "ec2_instance_ids" {
  value = aws_instance.efs_client[*].id
}

output "ec2_availability_zones" {
  value = aws_instance.efs_client[*].availability_zone
}

output "backup_vault_sydney" {
  value = aws_backup_vault.primary.name
}

