mock_provider "aws" {}

run "plan_route_tables" {
  command = apply
  variables {
    name                = "test"
    vpc_id              = "vpc-test"
    internet_gateway_id = "igw-test"
    nat_gateway_id      = "nat-test"
    public_subnet_id    = "subnet-public"
    private_subnet_id   = "subnet-private"
    tags                = {}
  }
  assert {
    condition     = tolist(aws_route_table.public.route)[0].gateway_id == "igw-test"
    error_message = "Public route table must use the Internet Gateway."
  }
  assert {
    condition     = tolist(aws_route_table.private.route)[0].nat_gateway_id == "nat-test"
    error_message = "Private route table must use the NAT Gateway."
  }
}
