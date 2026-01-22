variable "github_owner" {
  type        = string
  description = "GitHub org or user"
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name"
}

variable "state_bucket_arn" {
  type        = string
  description = "ARN of the Terraform state S3 bucket"
}

variable "logs_bucket_arn" {
  type        = string
  description = "ARN of the logs S3 bucket"
}

variable "lock_table_arn" {
  type        = string
  description = "ARN of the DynamoDB lock table"
}

variable "ecs_task_execution_role_arn" {
  type        = string
  description = "ARN of the ECS task execution role"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}
