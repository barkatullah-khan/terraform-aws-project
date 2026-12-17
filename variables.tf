variable "aws_region" {
  description = "Primary AWS region for Lab 4 resources."
  type        = string
  default     = "ap-southeast-2"
}

variable "backup_region" {
  description = "Destination region for cross-region AWS Backup copies."
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Short lowercase project prefix used in resource names."
  type        = string
  default     = "bootcamp-barkat-lab4"
}

variable "vpc_cidr" {
  description = "CIDR range for the Lab 4 VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "instance_type" {
  description = "Small EC2 type for the two EFS test clients."
  type        = string
  default     = "t3.micro"
}
