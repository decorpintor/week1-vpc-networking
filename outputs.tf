output "vpc_a_id" {
  value = module.vpc_a.vpc_id
}

output "vpc_b_id" {
  value = module.vpc_b.vpc_id
}

output "private_subnet_a_id" {
  value = module.vpc_a.private_subnet_id
}

output "private_subnet_b_id" {
  value = module.vpc_b.private_subnet_id
}

output "peering_connection_id" {
  value = module.peering.peering_connection_id
}

output "route_table_a_id" {
  value = module.routing.route_table_a_id
}

output "route_table_b_id" {
  value = module.routing.route_table_b_id
}