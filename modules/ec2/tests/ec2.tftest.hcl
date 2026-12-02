mock_provider "aws" {}

run "plan_locked_down_instances" {
  command = apply
  variables {
    name              = "test"
    vpc_id            = "vpc-test"
    public_subnet_id  = "subnet-public"
    private_subnet_id = "subnet-private"
    allowed_ssh_cidr  = "198.51.100.10/32"
    instance_type     = "t3.micro"
    tags              = {}
  }
  assert {
    condition     = tolist(tolist(aws_security_group.private.ingress)[0].security_groups)[0] == aws_security_group.public.id
    error_message = "Private SSH must be limited to the public EC2 security group."
  }
  assert {
    condition     = aws_instance.private.associate_public_ip_address == false && aws_instance.public.metadata_options[0].http_tokens == "required"
    error_message = "Private EC2 must not have a public IP and EC2 must require IMDSv2."
  }
}
