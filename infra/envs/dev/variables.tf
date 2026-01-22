variable "environment" {
  type        = string
  description = "Deployment environment name"
}

variable "region" {
  type        = string
  description = "AWS region"
}

variable "project_name" {
  type        = string
  description = "Project name for tagging and naming"
}

variable "azs" {
  type        = list(string)
  description = "Availability zones for the subnets"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets"
}

variable "waf_rate_limit" {
  type        = number
  description = "Default WAF rate limit for requests per 5 minutes"
  default     = 2000
}

variable "waf_allowed_countries" {
  type        = list(string)
  description = "Allowed country codes for WAF geo match"
  default     = ["US", "CA"]
}

variable "ip_allowlist" {
  type        = list(string)
  description = "Allowed IPs for WAF"
  default     = []
}

variable "ip_denylist" {
  type        = list(string)
  description = "Denied IPs for WAF"
  default     = []
}

variable "log_retention_days" {
  type        = number
  description = "Retention period for S3 logs"
  default     = 30
}

variable "github_owner" {
  type        = string
  description = "GitHub org or user for OIDC trust"
}

variable "github_repo" {
  type        = string
  description = "GitHub repo for OIDC trust"
}

variable "github_oidc_provider_arn" {
  type        = string
  description = "Existing GitHub OIDC provider ARN"
}

variable "bootstrap_state_key" {
  type        = string
  description = "Terraform state key for the bootstrap stack"
  default     = "enterprise-ddos-terraform-aws/bootstrap/terraform.tfstate"
}

variable "state_bucket_name" {
  type        = string
  description = "Terraform state bucket name"
}

variable "lock_table_name" {
  type        = string
  description = "DynamoDB lock table name"
}
