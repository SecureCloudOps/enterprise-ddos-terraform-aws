variable "vpc_id" {
  type        = string
  description = "VPC ID for ECS service"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for ECS tasks"
}

variable "alb_sg_id" {
  type        = string
  description = "ALB security group ID for ingress"
}

variable "target_group_arn" {
  type        = string
  description = "Target group ARN for the service"
}

variable "listener_arn" {
  type        = string
  description = "ALB listener ARN dependency"
}

variable "region" {
  type        = string
  description = "AWS region for logging"
}

variable "app_port" {
  type        = number
  description = "Application port for the container"
  default     = 80
}

variable "desired_count" {
  type        = number
  description = "Desired task count"
  default     = 2
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}
