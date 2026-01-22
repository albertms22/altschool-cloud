variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "bastion_instance_type" {
  description = "Instance type for bastion host"
  type        = string
  default     = "t3.micro"
}

variable "web_instance_type" {
  description = "Instance type for web servers"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "Instance type for database server"
  type        = string
  default     = "t3.small"
}

variable "my_ip" {
  description = "Your IP address for SSH access to bastion (in CIDR notation, e.g., 1.2.3.4/32)"
  type        = string
}

variable "ssh_password" {
  description = "Password for SSH user access"
  type        = string
  sensitive   = true
  default     = "TechCorp2024!"
}