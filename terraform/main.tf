data "aws_availability_zones" "available" { state = "available" }

locals {
  availability_zone = var.availability_zone != null ? var.availability_zone : data.aws_availability_zones.available.names[0]
}

module "vpc" {
  source              = "./modules/vpc"
  name                = var.project_name
  cidr_block          = var.vpc_cidr
  availability_zone   = local.availability_zone
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  tags                = var.tags
}

module "nat_gateway" {
  source           = "./modules/nat_gateway"
  name             = var.project_name
  public_subnet_id = module.vpc.public_subnet_id
  tags             = var.tags
  depends_on       = [module.vpc]
}

module "route_tables" {
  source              = "./modules/route_tables"
  name                = var.project_name
  vpc_id              = module.vpc.vpc_id
  internet_gateway_id = module.vpc.internet_gateway_id
  nat_gateway_id      = module.nat_gateway.nat_gateway_id
  public_subnet_id    = module.vpc.public_subnet_id
  private_subnet_id   = module.vpc.private_subnet_id
  tags                = var.tags
}

module "security_groups" {
  source           = "./modules/security_groups"
  name             = var.project_name
  vpc_id           = module.vpc.vpc_id
  allowed_ssh_cidr = var.allowed_ssh_cidr
  tags             = var.tags
}

module "ec2" {
  source                    = "./modules/ec2"
  name                      = var.project_name
  public_subnet_id          = module.vpc.public_subnet_id
  private_subnet_id         = module.vpc.private_subnet_id
  public_security_group_id  = module.security_groups.public_security_group_id
  private_security_group_id = module.security_groups.private_security_group_id
  key_name                  = var.key_name
  instance_type             = var.instance_type
  tags                      = var.tags
}
