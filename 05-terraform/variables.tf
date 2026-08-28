variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"   # Mumbai — closest to me
}

variable "project_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "azhar-devops-lab"
}

variable "instance_type" {
  description = "EC2 instance size (keep free-tier!)"
  type        = string
  default     = "t2.micro"
}
