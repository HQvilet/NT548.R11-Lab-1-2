mock_provider "aws" {}

run "plan_vpc_routing" {
  command = apply
  variables {
    name                = "test"
    cidr_block          = "10.0.0.0/16"
    availability_zone   = "ap-southeast-1a"
    public_subnet_cidr  = "10.0.1.0/24"
    private_subnet_cidr = "10.0.2.0/24"
    tags                = {}
  }
  assert {
    condition     = tolist(aws_route_table.public.route)[0].gateway_id == aws_internet_gateway.this.id
    error_message = "Public route table must use the Internet Gateway."
  }
  assert {
    condition     = tolist(aws_route_table.private.route)[0].nat_gateway_id == aws_nat_gateway.this.id
    error_message = "Private route table must use the NAT Gateway."
  }
}
