variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "availability_zone" {
  description = "Availability zone for both subnets"
  type        = string
  default     = "ap-south-1a"
}

variable "vpc1_cidr" {
  description = "CIDR block for VPC-1"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc2_cidr" {
  description = "CIDR block for VPC-2 (must NOT overlap with VPC-1)"
  type        = string
  default     = "20.0.0.0/16"
}

variable "subnet1_cidr" {
  description = "CIDR block for Subnet-1 (inside VPC-1)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "subnet2_cidr" {
  description = "CIDR block for Subnet-2 (inside VPC-2)"
  type        = string
  default     = "20.0.1.0/24"
}

# ---------- Bonus: test EC2 instances (Step 16) ----------

variable "create_test_instances" {
  description = "Create one EC2 instance in each VPC to test peering connectivity"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type. Leave empty (\"\") to auto-pick a Free Tier eligible type for your account/region."
  type        = string
  default     = ""
}

variable "key_name" {
  description = "Existing EC2 key pair name for SSH (leave empty to skip SSH key)"
  type        = string
  default     = ""
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR form for SSH access, e.g. 203.0.113.10/32"
  type        = string
  default     = "0.0.0.0/0"
}
