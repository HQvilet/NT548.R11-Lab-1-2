mock_provider "aws" {}

run "plan_secure_infrastructure" {
  command = apply
  variables {
    allowed_ssh_cidr  = "198.51.100.10/32"
    availability_zone = "ap-southeast-1a"
  }

  assert {
    condition     = module.vpc.public_subnet_id != module.vpc.private_subnet_id
    error_message = "Public and private subnets must be separate."
  }
  assert {
    condition     = module.ec2.public_instance_public_ip != null
    error_message = "Public EC2 must receive a public IP."
  }
}
