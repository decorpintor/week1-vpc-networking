variable "aws_region" {
  description = "AWS Region for the VPC networking lab"
  type        = string
  default     = "us-east-1"
}

variable "vpc_a_cidr" {
  description = "IPv4 CIDR block for VPC-A"
  type        = string
  default     = "10.10.0.0/16"

  validation {
    condition = (
      can(cidrhost(var.vpc_a_cidr, 0)) &&
      can(regex("^10\\.", var.vpc_a_cidr))
    )

    error_message = "VPC-A must use a valid IPv4 CIDR within 10.0.0.0/8."
  }
}

variable "vpc_b_cidr" {
  description = "IPv4 CIDR block for VPC-B"
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition = (
      can(cidrhost(var.vpc_b_cidr, 0)) &&
      can(regex("^10\\.", var.vpc_b_cidr))
    )

    error_message = "VPC-B must use a valid IPv4 CIDR within 10.0.0.0/8."
  }
}

variable "subnet_a_cidr" {
  description = "Private subnet CIDR for VPC-A"
  type        = string
  default     = "10.10.1.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_a_cidr, 0))
    error_message = "Subnet-A must be a valid CIDR block."
  }
}

variable "subnet_b_cidr" {
  description = "Private subnet CIDR for VPC-B"
  type        = string
  default     = "10.20.1.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_b_cidr, 0))
    error_message = "Subnet-B must be a valid CIDR block."
  }
}