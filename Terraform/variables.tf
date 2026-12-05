
variable "aws_region" {
  description = "AWS region for infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "clipvault-devops"
}

variable "app_instance_type" {
  description = "Application EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "monitor_instance_type" {
  description = "Monitoring EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "my_ip" {
  description = "Your public IP address with /32"
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip, 0))
    error_message = "Provide a valid IPv4 CIDR, such as 49.x.x.x/32."
  }
}

variable "public_key_path" {
  description = "Path to SSH public key"
  type        = string
}
