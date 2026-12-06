variable "project_name" {
  description = "Tên dự án / lab dùng để đặt tên và tag tài nguyên"
  type        = string
  default     = "nt548-lab1"
}

variable "vpc_cidr" {
  description = "Dải CIDR cho VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Danh sách CIDR cho các Public Subnet"
  type        = list(string)
  default     = ["10.10.1.0/24", "10.10.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Danh sách CIDR cho các Private Subnet"
  type        = list(string)
  default     = ["10.10.11.0/24", "10.10.12.0/24"]
}

variable "availability_zones" {
  description = "Danh sách Availability Zones trong ap-southeast-2"
  type        = list(string)
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "allowed_ssh_cidr" {
  description = "IP public CIDR được phép SSH (port 22) vào Public EC2"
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

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing AWS EC2 Key Pair name in ap-southeast-2"
  type        = string
}
