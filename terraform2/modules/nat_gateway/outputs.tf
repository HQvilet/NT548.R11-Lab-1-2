output "nat_gateway_id" {
  description = "ID của NAT Gateway"
  value       = aws_nat_gateway.main.id
}

output "nat_eip_public_ip" {
  description = "Public IP của Elastic IP gắn với NAT Gateway"
  value       = aws_eip.nat.public_ip
}