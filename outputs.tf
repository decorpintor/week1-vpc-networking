output "vpc_a_id" {
  value = aws_vpc.a.id
}

output "vpc_b_id" {
  value = aws_vpc.b.id
}

output "private_subnet_a_id" {
  value = aws_subnet.a_private.id
}

output "private_subnet_b_id" {
  value = aws_subnet.b_private.id
}

output "peering_connection_id" {
  value = aws_vpc_peering_connection.a_to_b.id
}

output "route_table_a_id" {
  value = aws_route_table.a_private.id
}

output "route_table_b_id" {
  value = aws_route_table.b_private.id
}
