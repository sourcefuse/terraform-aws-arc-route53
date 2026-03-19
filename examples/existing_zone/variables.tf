variable "domain_name" {
  description = "Your existing Route 53 domain name"
  type        = string
  default     = "arc-poc.link"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "testing"
}

variable "enable_health_checks" {
  description = "Enable health checks for testing"
  type        = bool
  default     = false
}
