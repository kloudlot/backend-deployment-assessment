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

variable "admin_cidr" {
  description = "Public IP CIDR allowed to SSH into the Bastion"
  type        = string
}

variable "public_key_path" {
  description = "Path to the SSH public key used for EC2 access"
  type        = string
  default     = "~/.ssh/backend-assessment-key.pub"
}