variable "vpc_a_id" {
  description = "ID of the requester VPC"
  type        = string
}

variable "vpc_b_id" {
  description = "ID of the accepter VPC"
  type        = string
}

variable "peering_name" {
  description = "Name assigned to the VPC peering connection"
  type        = string

  default = "VPC-A-to-VPC-B"
}