variable "vpc_name" {
  description = "Name assigned to the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR block for the private subnet"
  type        = string
}