mock_provider "aws" {}

run "plan_locked_down_instances" {
  command = apply
  variables {
    name                      = "test"
    public_subnet_id          = "subnet-public"
    private_subnet_id         = "subnet-private"
    public_security_group_id  = "sg-public"
    private_security_group_id = "sg-private"
    instance_type             = "t3.micro"
    tags                      = {}
  }
  assert {
    condition     = aws_instance.private.associate_public_ip_address == false && aws_instance.public.metadata_options[0].http_tokens == "required"
    error_message = "Private EC2 must not have a public IP and EC2 must require IMDSv2."
  }
}
