variable "aws_region" {
  type        = string
  description = "AWS region for resources"
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  description = "Project name used for resource naming"
  default     = "secure-app"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
  default     = "prod"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for VPC"
  default     = "10.0.0.0/16"
}

variable "domain_name" {
  type        = string
  description = "Domain name for Route53 hosted zone"
  default     = "example.com"
}

variable "openai_api_key" {
  type        = string
  description = "OpenAI API key for AI services"
  sensitive   = true
  default     = ""
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags to apply to all resources"
  default = {
    Project     = "Secure Application"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "CIDR blocks allowed to access the ALB"
  default     = ["0.0.0.0/0"]
}

variable "rotation_lambda_arn" {
  type        = string
  description = "ARN of Lambda function for secrets rotation (optional)"
  default     = ""
}
