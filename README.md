# Week 1: AWS VPC Peering with Terraform

Creates two same-account, same-region VPCs, one private subnet per VPC, an automatically accepted peering connection, and bidirectional routes. No EC2 instances or internet gateways are created.

## Network

| Network | CIDR | Subnet |
| --- | --- | --- |
| VPC-A | 10.10.0.0/16 | 10.10.1.0/24 |
| VPC-B | 10.20.0.0/16 | 10.20.1.0/24 |

## Local checks (no AWS account needed)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

`terraform init` downloads the AWS provider and needs internet access, but not AWS credentials. `terraform validate` requires provider initialization. Without initialization, only `terraform fmt` and manual inspection are available.

## Deploy later (AWS account and credentials required)

```bash
aws sts get-caller-identity
terraform init
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
```

Review the plan and costs before applying. Peering and VPCs do not create test instances; to test actual connectivity, add private instances or another controlled test endpoint and configure security groups, NACLs, and management access.

## Deliberate routing failure (after deployment)

In AWS VPC Console, temporarily remove the route to `10.10.0.0/16` from RT-B-Private. Test connectivity, inspect the effective subnet route table, then restore the route by running `terraform apply` (or restore manually and reconcile state). Never do this in production.

## Cleanup

```bash
terraform destroy
```

Terraform state may contain sensitive infrastructure metadata; do not commit it to Git.
# week1-vpc-networking
AWS Advanced VPC Networking | Terraform | GitHub Actions | Checkov

Project Overview

A modular Infrastructure as Code project that defines two private AWS VPC networks connected through VPC peering.

Architecture
VPC-A: 10.10.0.0/16
VPC-B: 10.20.0.0/16
One private subnet per VPC
Bidirectional VPC peering routes
VPC Flow Logs with CloudWatch integration
Customer-managed KMS encryption
Technologies
Terraform 1.17.3
AWS Provider 5.100.0
GitHub Actions
Checkov
Python
Git
Ubuntu WSL2
Security Controls
Restricted default security groups
VPC Flow Logs
365-day CloudWatch log retention
KMS encryption
Automated security checks
Validation Results
Terraform configuration validated
57 Checkov checks passed
0 security findings in the latest verified scan
GitHub Actions CI successful
Local routing simulation completed
Deployment Status

Not deployed to AWS.

Terraform validation and static security scanning were performed without an AWS account.

The local Linux networking lab demonstrated bidirectional routing and deliberate return-route failure recovery.

Future Improvements
AWS deployment and connectivity testing
Terraform automated tests
VPC endpoint configuration
Transit Gateway integration
Network monitoring enhancements