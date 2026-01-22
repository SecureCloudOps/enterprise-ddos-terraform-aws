output "alb_web_acl_arn" {
  value       = aws_wafv2_web_acl.alb.arn
  description = "ALB Web ACL ARN"
}

output "alb_web_acl_id" {
  value       = aws_wafv2_web_acl.alb.id
  description = "ALB Web ACL ID"
}

output "cloudfront_web_acl_arn" {
  value       = aws_wafv2_web_acl.cloudfront.arn
  description = "CloudFront Web ACL ARN"
}

output "cloudfront_web_acl_id" {
  value       = aws_wafv2_web_acl.cloudfront.id
  description = "CloudFront Web ACL ID"
}

output "web_acl_arn" {
  value       = aws_wafv2_web_acl.cloudfront.arn
  description = "Web ACL ARN (CloudFront)"
}

output "web_acl_id" {
  value       = aws_wafv2_web_acl.cloudfront.id
  description = "Web ACL ID (CloudFront)"
}

output "web_acl_name" {
  value       = aws_wafv2_web_acl.cloudfront.name
  description = "Web ACL name (CloudFront)"
}
