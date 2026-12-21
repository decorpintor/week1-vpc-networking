# ==========================================================
# WEEK 1 - ADVANCED AWS VPC NETWORKING
# Reusable Secure VPC Module
#
# Creates:
# 1. AWS VPC
# 2. Private Subnet
# 3. Restricted Default Security Group
# 4. Customer-Managed KMS Key
# 5. KMS Alias
# 6. Encrypted CloudWatch Log Group
# 7. IAM Role for VPC Flow Logs
# 8. IAM Policy for Log Delivery
# 9. VPC Flow Logs
#
# Security controls:
# CKV2_AWS_11 - VPC Flow Logs
# CKV2_AWS_12 - Default Security Group
# CKV_AWS_158 - CloudWatch KMS Encryption
# CKV_AWS_338 - CloudWatch Log Retention
# ==========================================================


# ----------------------------------------------------------
# 1. AWS ACCOUNT AND REGION INFORMATION
# ----------------------------------------------------------

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_partition" "current" {}


# ----------------------------------------------------------
# 2. CREATE AWS VPC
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
# 3. CREATE PRIVATE SUBNET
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
# 4. RESTRICT DEFAULT SECURITY GROUP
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
# 5. DEFINE CLOUDWATCH LOG GROUP NAME
# ----------------------------------------------------------

locals {
  flow_log_group_name = "/aws/vpc/flowlogs/${var.vpc_name}"
}


# ----------------------------------------------------------
# 6. CUSTOMER-MANAGED KMS KEY
# ----------------------------------------------------------

resource "aws_kms_key" "cloudwatch" {
  description = "KMS key for ${var.vpc_name} VPC Flow Logs"

  enable_key_rotation = true

  deletion_window_in_days = 30

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "EnableAccountAdministration"
        Effect = "Allow"

        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }

        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogs"
        Effect = "Allow"

        Principal = {
          Service = "logs.${data.aws_region.current.name}.amazonaws.com"
        }

        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]

        Resource = "*"

        Condition = {
          ArnEquals = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:${data.aws_partition.current.partition}:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:${local.flow_log_group_name}"
          }
        }
      }
    ]
  })

  tags = {
    Name = "${var.vpc_name}-CloudWatch-KMS"
  }
}


# ----------------------------------------------------------
# 7. CREATE KMS ALIAS
# ----------------------------------------------------------

resource "aws_kms_alias" "cloudwatch" {
  name = "alias/${lower(var.vpc_name)}-flowlogs"

  target_key_id = aws_kms_key.cloudwatch.key_id
}


# ----------------------------------------------------------
# 8. CREATE ENCRYPTED CLOUDWATCH LOG GROUP
# Checkov: CKV_AWS_158 and CKV_AWS_338
# ----------------------------------------------------------

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name = local.flow_log_group_name

  retention_in_days = 365

  kms_key_id = aws_kms_key.cloudwatch.arn

  tags = {
    Name = "${var.vpc_name}-Flow-Logs"
  }
}


# ----------------------------------------------------------
# 9. IAM ROLE FOR VPC FLOW LOGS
# ----------------------------------------------------------

resource "aws_iam_role" "vpc_flow_logs" {
  name_prefix = "vpc-flow-logs-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowVPCFlowLogsService"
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
# 10. IAM POLICY FOR CLOUDWATCH LOG DELIVERY
# ----------------------------------------------------------

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "VPCFlowLogsCloudWatchPolicy"

  role = aws_iam_role.vpc_flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowLogStreamDelivery"
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]

        Resource = "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
      },
      {
        Sid    = "AllowDescribeLogGroups"
        Effect = "Allow"

        Action = [
          "logs:DescribeLogGroups"
        ]

        Resource = "*"
      }
    ]
  })
}


# ----------------------------------------------------------
# 11. ENABLE VPC FLOW LOGS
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
