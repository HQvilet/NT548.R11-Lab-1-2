output "vpc_id" { value = module.vpc.vpc_id }
output "public_instance_public_ip" { value = module.ec2.public_instance_public_ip }
output "private_instance_id" { value = module.ec2.private_instance_id }
