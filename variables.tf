variable "aws_region" {
  description = "AWS region for both VPCs and peering."
  type        = string
  default     = "us-east-1"
}

variable "vpc_a_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "vpc_b_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "subnet_a_cidr" {
  type    = string
  default = "10.10.1.0/24"
}

variable "subnet_b_cidr" {
  type    = string
  default = "10.20.1.0/24"
}
