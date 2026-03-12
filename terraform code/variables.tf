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

variable "eks_cluster_version" {
  type        = string
  description = "Kubernetes version for EKS cluster"
  default     = "1.28"
}

variable "eks_node_instance_types" {
  type        = list(string)
  description = "Instance types for EKS node group"
  default     = ["t3.medium"]
}

variable "eks_node_desired_size" {
  type        = number
  description = "Desired number of EKS nodes"
  default     = 3
}

variable "eks_node_max_size" {
  type        = number
  description = "Maximum number of EKS nodes"
  default     = 5
}

variable "eks_node_min_size" {
  type        = number
  description = "Minimum number of EKS nodes"
  default     = 2
}

variable "cloudwatch_log_retention_days" {
  type        = number
  description = "Number of days to retain CloudWatch logs"
  default     = 30
}

variable "s3_log_expiration_days" {
  type        = number
  description = "Number of days before S3 logs expire"
  default     = 90
}

variable "waf_rate_limit" {
  type        = number
  description = "Rate limit for WAF (requests per 5 minutes per IP)"
  default     = 2000
}

variable "enable_deletion_protection" {
  type        = bool
  description = "Enable deletion protection for ALB"
  default     = true
}

variable "availability_zones_count" {
  type        = number
  description = "Number of availability zones to use (max 2)"
  default     = 2
  validation {
    condition     = var.availability_zones_count >= 2 && var.availability_zones_count <= 3
    error_message = "Must use between 2 and 3 availability zones for high availability."
  }
}

variable "alb_health_check_interval" {
  type        = number
  description = "Health check interval in seconds for ALB target group"
  default     = 30
}

variable "secrets_rotation_days" {
  type        = number
  description = "Number of days before automatic secrets rotation"
  default     = 30
}
