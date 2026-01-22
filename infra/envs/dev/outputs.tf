output "cloudfront_domain_name" {
  value       = module.cloudfront.distribution_domain_name
  description = "CloudFront distribution domain name"
}

output "alb_dns_name" {
  value       = module.alb.alb_dns_name
  description = "ALB DNS name"
}

output "logs_bucket_name" {
  value       = module.logging.logs_bucket_name
  description = "S3 bucket for logs"
}

output "waf_web_acl_name" {
  value       = module.waf.web_acl_name
  description = "WAF web ACL name"
}

output "gha_role_arn" {
  value       = module.iam_oidc.role_arn
  description = "GitHub Actions IAM role ARN"
}
