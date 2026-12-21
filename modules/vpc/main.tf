# ==========================================================
# WEEK 1 - ADVANCED AWS VPC NETWORKING
# Reusable Terraform VPC Module
#
# Resources:
# 1. AWS VPC
# 2. Private Subnet
# 3. Restricted Default Security Group
# 4. CloudWatch Log Group
# 5. IAM Role for VPC Flow Logs
# 6. IAM Policy for CloudWatch Logs Delivery
# 7. VPC Flow Logs
#
# Checkov:
# CKV2_AWS_11 - Enable VPC Flow Logs
# CKV2_AWS_12 - Restrict Default Security Group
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
  vpc_id     = aws_vpc.this.id
  cidr_block = var.private_subnet_cidr

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.vpc_name}-Private-Subnet"
  }
}


# ----------------------------------------------------------
# 3. RESTRICT DEFAULT SECURITY GROUP
# Checkov: CKV2_AWS_12
# ----------------------------------------------------------

resource "aws_default_security_group" "restricted" {
  vpc_id = aws_vpc.this.id

  ingress = []
  egress  = []

  tags = {
    Name = "${var.vpc_name}-Restricted-Default-SG"
  }
}


# ----------------------------------------------------------
# 4. CREATE CLOUDWATCH LOG GROUP
# Stores VPC Flow Logs for 7 days
# ----------------------------------------------------------

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name = "/aws/vpc/flowlogs/${var.vpc_name}"

  retention_in_days = 7

  tags = {
    Name = "${var.vpc_name}-Flow-Logs"
  }
}


# ----------------------------------------------------------
# 5. CREATE IAM ROLE FOR VPC FLOW LOGS
# ----------------------------------------------------------

resource "aws_iam_role" "vpc_flow_logs" {
  name_prefix = "vpc-flow-logs-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.vpc_name}-Flow-Logs-Role"
  }
}


# ----------------------------------------------------------
# 6. IAM POLICY FOR CLOUDWATCH LOG DELIVERY
# ----------------------------------------------------------

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "VPCFlowLogsCloudWatchPolicy"

  role = aws_iam_role.vpc_flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]

        Resource = [
          "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
        ]
      }
    ]
  })
}


# ----------------------------------------------------------
# 7. ENABLE VPC FLOW LOGS
# Checkov: CKV2_AWS_11
# ----------------------------------------------------------

resource "aws_flow_log" "vpc" {
  vpc_id = aws_vpc.this.id

  traffic_type = "ALL"

  log_destination_type = "cloud-watch-logs"

  log_destination = aws_cloudwatch_log_group.vpc_flow_logs.arn

  iam_role_arn = aws_iam_role.vpc_flow_logs.arn

  tags = {
    Name = "${var.vpc_name}-VPC-Flow-Logs"
  }

  depends_on = [
    aws_iam_role_policy.vpc_flow_logs
  ]
}