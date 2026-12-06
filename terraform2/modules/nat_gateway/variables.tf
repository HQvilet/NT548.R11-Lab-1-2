variable "project_name" {
  description = "Tên dự án / lab dùng để đặt tên tài nguyên"
  type        = string
}

variable "public_subnet_id" {
  description = "ID của Public Subnet nơi đặt NAT Gateway"
  type        = string
}

variable "internet_gateway_id" {
  description = "ID của Internet Gateway (đảm bảo IGW đã sẵn sàng trước khi tạo NAT Gateway)"
  type        = string
}