variable "retention_days" {
  type        = number
  description = "Days to retain logs in S3"
  default     = 30
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}
