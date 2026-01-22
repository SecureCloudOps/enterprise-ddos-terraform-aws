variable "environment" {
  type        = string
  description = "Environment name"
}

variable "rate_limit" {
  type        = number
  description = "Requests per 5 minutes per IP before blocking"
  default     = 2000
}

variable "allowed_countries" {
  type        = list(string)
  description = "Allowed country codes for geo match"
  default     = ["US", "CA"]
}

variable "ip_allowlist" {
  type        = list(string)
  description = "List of IPs allowed to bypass other rules"
  default     = []
}

variable "ip_denylist" {
  type        = list(string)
  description = "List of IPs to always block"
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
}
