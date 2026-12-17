# Route table for VPC-A
resource "aws_route_table" "a" {
  vpc_id = var.vpc_a_id

  tags = {
    Name = "RT-A-Private"
  }
}

# Route table for VPC-B
resource "aws_route_table" "b" {
  vpc_id = var.vpc_b_id

  tags = {
    Name = "RT-B-Private"
  }
}

# Associate VPC-A private subnet
resource "aws_route_table_association" "a" {
  subnet_id      = var.subnet_a_id
  route_table_id = aws_route_table.a.id
}

# Associate VPC-B private subnet
resource "aws_route_table_association" "b" {
  subnet_id      = var.subnet_b_id
  route_table_id = aws_route_table.b.id
}

# Route from VPC-A to VPC-B
resource "aws_route" "a_to_b" {
  route_table_id            = aws_route_table.a.id
  destination_cidr_block    = var.vpc_b_cidr
  vpc_peering_connection_id = var.peering_connection_id
}

# Route from VPC-B to VPC-A
resource "aws_route" "b_to_a" {
  route_table_id            = aws_route_table.b.id
  destination_cidr_block    = var.vpc_a_cidr
  vpc_peering_connection_id = var.peering_connection_id
}