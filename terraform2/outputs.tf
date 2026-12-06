output "vpc_id" {
  description = "ID của VPC vừa tạo"
  value       = module.vpc.vpc_id
}

output "internet_gateway_id" {
  description = "ID của Internet Gateway"
  value       = module.vpc.internet_gateway_id
}

output "default_security_group_id" {
  description = "ID của Default Security Group thuộc VPC"
  value       = module.vpc.default_security_group_id
}

output "public_subnet_ids" {
  description = "Danh sách ID các Public Subnet"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Danh sách ID các Private Subnet"
  value       = module.vpc.private_subnet_ids
}

output "public_route_table_id" {
  description = "ID của Public Route Table"
  value       = module.route_tables.public_route_table_id
}

output "private_route_table_id" {
  description = "ID của Private Route Table"
  value       = module.route_tables.private_route_table_id
}

output "nat_gateway_id" {
  description = "ID của NAT Gateway"
  value       = module.nat_gateway.nat_gateway_id
}

output "nat_eip_public_ip" {
  description = "Public IP của NAT Gateway"
  value       = module.nat_gateway.nat_eip_public_ip
}

output "public_ec2_id" {
  description = "ID của Public EC2"
  value       = module.ec2.public_ec2_id
}

output "public_ec2_public_ip" {
  description = "Public IP của Public EC2"
  value       = module.ec2.public_ec2_public_ip
}

output "private_ec2_id" {
  description = "ID của Private EC2"
  value       = module.ec2.private_ec2_id
}

output "private_ec2_private_ip" {
  description = "Private IP của Private EC2"
  value       = module.ec2.private_ec2_private_ip
}

output "public_ec2_sg_id" {
  description = "ID của Public EC2 Security Group"
  value       = module.security_groups.public_ec2_sg_id
}

output "private_ec2_sg_id" {
  description = "ID của Private EC2 Security Group"
  value       = module.security_groups.private_ec2_sg_id
}