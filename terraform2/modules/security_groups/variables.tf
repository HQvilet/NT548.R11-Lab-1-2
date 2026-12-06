variable "project_name" {
  description = "Tên dự án / lab"
  type        = string
}

variable "vpc_id" {
  description = "ID của VPC"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "IP public CIDR được phép SSH (port 22) vào Public EC2, ví dụ x.x.x.x/32"
  type        = string
}

variable "private_allowed_ports" {
  description = "Danh sách TCP port cho phép đi từ Public EC2 SG sang Private EC2 SG"
  type        = list(number)
  default     = [22]
}

variable "enable_public_ssh" {
  description = "Bật/tắt rule SSH từ allowed_ssh_cidr vào Public EC2"
  type        = bool
  default     = true
}