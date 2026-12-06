variable "project_name" {
  description = "Tên dự án / lab dùng để đặt tên tài nguyên"
  type        = string
}

variable "vpc_id" {
  description = "ID của VPC"
  type        = string
}

variable "internet_gateway_id" {
  description = "ID của Internet Gateway cho Public Route Table"
  type        = string
}

variable "nat_gateway_id" {
  description = "ID của NAT Gateway cho Private Route Table (nếu chưa tạo có thể để null)"
  type        = string
  default     = null
}

variable "public_subnet_ids" {
  description = "Danh sách ID các Public Subnet"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Danh sách ID các Private Subnet"
  type        = list(string)
}