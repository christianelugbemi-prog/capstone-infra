variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "capstone"
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 80
}

variable "ecr_repo_name" {
  description = "ECR repository name"
  type        = string
  default     = "capstone-app"
}
variable "ssh_key_name" {
  description = "SSH key pair name for EC2 instances"
  type        = string
  default     = "capstone-key"
}

variable "ssh_public_key" {
  description = "Public SSH key material for EC2 instances"
  type        = string
  default     = ""
}