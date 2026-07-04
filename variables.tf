variable "aws_region" {
  description = "AWS region to deploy the VPC"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
  default     = "cursor-vpc"
}

variable "availability_zones" {
  description = "Availability zones for public subnets"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "nat_gateway_public_subnet_index" {
  description = "Index of the public subnet where the NAT gateway is placed"
  type        = number
  default     = 0

  validation {
    condition     = var.nat_gateway_public_subnet_index >= 0 && var.nat_gateway_public_subnet_index < length(var.public_subnet_cidrs)
    error_message = "nat_gateway_public_subnet_index must be a valid index into public_subnet_cidrs."
  }
}

variable "ec2_instance_type" {
  description = "Instance type for application EC2 instances"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB for application instances"
  type        = number
  default     = 30
}

variable "app_port" {
  description = "Port exposed by httpd on application instances"
  type        = number
  default     = 80
}

variable "alb_health_check_path" {
  description = "HTTP path used by the ALB target group health check"
  type        = string
  default     = "/"
}

variable "asg_min_size" {
  description = "Minimum number of application instances in the Auto Scaling group"
  type        = number
  default     = 2

  validation {
    condition     = var.asg_min_size >= 1 && var.asg_min_size <= length(var.private_subnet_cidrs)
    error_message = "asg_min_size must be at least 1 and no greater than the number of private subnets."
  }
}

variable "asg_max_size" {
  description = "Maximum number of application instances in the Auto Scaling group"
  type        = number
  default     = 6

  validation {
    condition     = var.asg_max_size >= var.asg_min_size
    error_message = "asg_max_size must be greater than or equal to asg_min_size."
  }
}

variable "asg_cpu_target" {
  description = "Target average CPU utilization percentage for Auto Scaling"
  type        = number
  default     = 70
}

variable "asg_health_check_grace_period" {
  description = "Seconds to wait before checking instance health after launch"
  type        = number
  default     = 300
}

variable "ami_name_pattern" {
  description = "Name pattern used to look up the Amazon Linux 2026 AMI"
  type        = string
  default     = "al2026-ami-*-x86_64"
}

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
