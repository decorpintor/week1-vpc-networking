variable "vpc_a_id" {
  description = "ID of VPC-A"
  type        = string
}

variable "vpc_b_id" {
  description = "ID of VPC-B"
  type        = string
}

variable "subnet_a_id" {
  description = "Private subnet ID in VPC-A"
  type        = string
}

variable "subnet_b_id" {
  description = "Private subnet ID in VPC-B"
  type        = string
}

variable "vpc_a_cidr" {
  description = "CIDR block of VPC-A"
  type        = string
}

variable "vpc_b_cidr" {
  description = "CIDR block of VPC-B"
  type        = string
}

variable "peering_connection_id" {
  description = "VPC peering connection ID"
  type        = string
}