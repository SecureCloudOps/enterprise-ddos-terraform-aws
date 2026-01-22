output "logs_bucket_name" {
  value       = aws_s3_bucket.logs.bucket
  description = "Logs bucket name"
}

output "logs_bucket_arn" {
  value       = aws_s3_bucket.logs.arn
  description = "Logs bucket ARN"
}

output "logs_bucket_policy_id" {
  value       = aws_s3_bucket_policy.logs.id
  description = "Logs bucket policy ID"
}
