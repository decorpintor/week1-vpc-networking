# ==========================================================
# WEEK 1 - AWS ADVANCED VPC NETWORKING
# Reusable Terraform VPC Module
#
# Creates:
# 1. AWS VPC
# 2. Private Subnet
# 3. Restricted Default Security Group
# ==========================================================


# ----------------------------------------------------------
# 1. CREATE AWS VPC
# ----------------------------------------------------------

resource "aws_vpc" "this" {

  cidr_block = var.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = var.vpc_name
  }
}


# ----------------------------------------------------------
# 2. CREATE PRIVATE SUBNET
# ----------------------------------------------------------

resource "aws_subnet" "private" {

  vpc_id = aws_vpc.this.id

  cidr_block = var.private_subnet_cidr

  # Do not automatically assign public IPv4 addresses
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.vpc_name}-Private-Subnet"
  }
}


# ----------------------------------------------------------
# 3. RESTRICT DEFAULT SECURITY GROUP
# Checkov Policy: CKV2_AWS_12
# ----------------------------------------------------------

resource "aws_default_security_group" "restricted" {

  vpc_id = aws_vpc.this.id

  # No inbound traffic allowed
  ingress = []

  # No outbound traffic allowed
  egress = []

  tags = {
    Name = "${var.vpc_name}-Restricted-Default-SG"
  }
}