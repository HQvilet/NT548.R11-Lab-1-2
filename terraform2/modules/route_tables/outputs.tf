output "public_route_table_id" {
  description = "ID của Public Route Table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID của Private Route Table"
  value       = aws_route_table.private.id
}

output "public_route_table_association_ids" {
  description = "Danh sách ID Public Route Table Associations"
  value       = aws_route_table_association.public[*].id
}

output "private_route_table_association_ids" {
  description = "Danh sách ID Private Route Table Associations"
  value       = aws_route_table_association.private[*].id
}