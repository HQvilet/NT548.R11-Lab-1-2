mock_provider "aws" {}

run "plan_vpc_subnets" {
  command = apply
  variables {
    name                = "test"
    cidr_block          = "10.0.0.0/16"
    availability_zone   = "ap-southeast-2a"
    public_subnet_cidr  = "10.0.1.0/24"
    private_subnet_cidr = "10.0.2.0/24"
    tags                = {}
  }
  assert {
    condition     = aws_subnet.public.id != aws_subnet.private.id
    error_message = "Public and private subnets must be separate."
  }
  assert {
    condition     = aws_internet_gateway.this.vpc_id == aws_vpc.this.id
    error_message = "Internet Gateway must be attached to the VPC."
  }
}
