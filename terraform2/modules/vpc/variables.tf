variable "project_name" {
  description = "Tên dự án / lab"
  type        = string
}

variable "vpc_cidr" {
  description = "Dải CIDR của VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Danh sách CIDR của Public Subnet"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Danh sách CIDR của Private Subnet"
  type        = list(string)
}

variable "availability_zones" {
  description = "Danh sách Availability Zones"
  type        = list(string)
}