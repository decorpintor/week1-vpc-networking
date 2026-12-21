output "route_table_a_id" {
  description = "Private route table ID for VPC-A"
  value       = aws_route_table.a.id
}

output "route_table_b_id" {
  description = "Private route table ID for VPC-B"
  value       = aws_route_table.b.id
}