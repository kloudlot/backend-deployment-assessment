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

variable "instance_type" {
  description = "EC2 instance type for assessment resources"
  type        = string
  default     = "t3.medium"
}

variable "mongo_root_username" {
  description = "MongoDB root username"
  type        = string
  default     = "admin"
}

variable "mongo_root_password" {
  description = "MongoDB root password"
  type        = string
  sensitive   = true
}

variable "backend_instance_type" {
  description = "EC2 instance type for the backend server"
  type        = string
  default     = "t3.medium"
}