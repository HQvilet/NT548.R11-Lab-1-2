output "vpc_id" {
  description = "ID của VPC"
  value       = aws_vpc.main.id
}

output "internet_gateway_id" {
  description = "ID của Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "default_security_group_id" {
  description = "ID của Default Security Group"
  value       = aws_default_security_group.default.id
}

output "public_subnet_ids" {
  description = "Danh sách ID của các Public Subnet"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Danh sách ID của các Private Subnet"
  value       = aws_subnet.private[*].id
}