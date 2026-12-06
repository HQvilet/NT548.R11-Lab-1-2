module "vpc" {
  source = "./modules/vpc"

  project_name         = var.project_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "nat_gateway" {
  source = "./modules/nat_gateway"

  project_name        = var.project_name
  public_subnet_id    = module.vpc.public_subnet_ids[0]
  internet_gateway_id = module.vpc.internet_gateway_id
}

module "route_tables" {
  source = "./modules/route_tables"

  project_name        = var.project_name
  vpc_id              = module.vpc.vpc_id
  internet_gateway_id = module.vpc.internet_gateway_id
  nat_gateway_id      = module.nat_gateway.nat_gateway_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  private_subnet_ids  = module.vpc.private_subnet_ids
}

module "security_groups" {
  source = "./modules/security_groups"

  project_name          = var.project_name
  vpc_id                = module.vpc.vpc_id
  allowed_ssh_cidr      = var.allowed_ssh_cidr
  private_allowed_ports = var.private_allowed_ports
  enable_public_ssh     = var.enable_public_ssh
}

module "ec2" {
  source = "./modules/ec2"

  project_name      = var.project_name
  ami_id            = "ami-02929a2256f3ab695"
  instance_type     = var.instance_type
  key_name          = var.key_name
  public_subnet_id  = module.vpc.public_subnet_ids[0]
  private_subnet_id = module.vpc.private_subnet_ids[0]
  public_sg_ids     = [module.security_groups.public_ec2_sg_id]
  private_sg_ids    = [module.security_groups.private_ec2_sg_id]
  nat_gateway_id    = module.nat_gateway.nat_gateway_id
  route_dependencies = concat(
    module.route_tables.public_route_table_association_ids,
    module.route_tables.private_route_table_association_ids
  )
}