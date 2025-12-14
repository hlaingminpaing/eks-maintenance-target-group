variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "ap-southeast-7"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "maintenance"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "maintenance_message" {
  description = "Maintenance message to display"
  type        = string
  default     = "We'll be back soon! Our site is currently undergoing scheduled maintenance."
}
