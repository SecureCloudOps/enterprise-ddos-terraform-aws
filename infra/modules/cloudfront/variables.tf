variable "alb_dns_name" {
  type        = string
  description = "ALB DNS name for the origin"
}

variable "waf_web_acl_id" {
  type        = string
  description = "WAF web ACL ARN for CloudFront (WAFv2)"
}

variable "logs_bucket_name" {
  type        = string
  description = "S3 bucket name for CloudFront logs"
}

variable "logs_prefix" {
  type        = string
  description = "S3 prefix for CloudFront logs"
  default     = "cloudfront/"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}
