mock_provider "aws" {}

run "plan_security_groups" {
  command = apply
  variables {
    name             = "test"
    vpc_id           = "vpc-test"
    allowed_ssh_cidr = "198.51.100.10/32"
    tags             = {}
  }
  assert {
    condition     = tolist(tolist(aws_security_group.private.ingress)[0].security_groups)[0] == aws_security_group.public.id
    error_message = "Private SSH must be limited to the public EC2 security group."
  }
}
