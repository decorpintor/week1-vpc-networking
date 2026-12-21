# Reusable AWS VPC Peering Module
# Supports VPCs in the same AWS account and Region.

resource "aws_vpc_peering_connection" "this" {

  vpc_id      = var.vpc_a_id
  peer_vpc_id = var.vpc_b_id

  auto_accept = true

  tags = {
    Name = var.peering_name
  }
}