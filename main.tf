# Create VPC-A
module "vpc_a" {
  source = "./modules/vpc"

  vpc_name            = "VPC-A"
  vpc_cidr            = var.vpc_a_cidr
  private_subnet_cidr = var.subnet_a_cidr
}

# Create VPC-B
module "vpc_b" {
  source = "./modules/vpc"

  vpc_name            = "VPC-B"
  vpc_cidr            = var.vpc_b_cidr
  private_subnet_cidr = var.subnet_b_cidr
}

# Establish VPC peering
module "peering" {
  source = "./modules/peering"

  vpc_a_id     = module.vpc_a.vpc_id
  vpc_b_id     = module.vpc_b.vpc_id
  peering_name = "VPC-A-to-VPC-B"
}

# Configure bidirectional routing
module "routing" {
  source = "./modules/routing"

  vpc_a_id              = module.vpc_a.vpc_id
  vpc_b_id              = module.vpc_b.vpc_id
  subnet_a_id           = module.vpc_a.private_subnet_id
  subnet_b_id           = module.vpc_b.private_subnet_id
  vpc_a_cidr            = var.vpc_a_cidr
  vpc_b_cidr            = var.vpc_b_cidr
  peering_connection_id = module.peering.peering_connection_id
}