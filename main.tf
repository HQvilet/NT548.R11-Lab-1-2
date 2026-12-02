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
module "ec2" {
  source            = "./modules/ec2"
  name              = var.project_name
  vpc_id            = module.vpc.vpc_id
  public_subnet_id  = module.vpc.public_subnet_id
  private_subnet_id = module.vpc.private_subnet_id
  allowed_ssh_cidr  = var.allowed_ssh_cidr
  key_name          = var.key_name
  instance_type     = var.instance_type
  tags              = var.tags
}
