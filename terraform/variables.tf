variable "aws_region" {
  description = "The AWS region to deploy resources"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Much To Do"
  type        = string
  default     = "backend-deployment-assessment"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}