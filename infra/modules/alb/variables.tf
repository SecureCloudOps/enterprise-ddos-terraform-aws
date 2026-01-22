variable "vpc_id" {
  type        = string
  description = "VPC ID for the ALB"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs for the ALB"
}

variable "health_check_path" {
  type        = string
  description = "Health check path for the target group"
  default     = "/health"
}

variable "logs_bucket_name" {
  type        = string
  description = "S3 bucket name for ALB access logs"
}

variable "logs_prefix" {
  type        = string
  description = "S3 prefix for ALB access logs"
  default     = "alb"
}

variable "logs_bucket_policy_depends_on" {
  type        = any
  description = "Dependency to ensure log bucket policy exists before enabling access logs"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}
