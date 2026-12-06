variable "project_name" {
  description = "Tên dự án / lab"
  type        = string
}

variable "ami_id" {
  description = "AMI ID dùng cho EC2 instances"
  type        = string
}

variable "instance_type" {
  description = "Loại EC2 instance"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Tên AWS EC2 Key Pair đã tồn tại trong ap-southeast-2"
  type        = string
}

variable "public_subnet_id" {
  description = "ID Public Subnet đặt Public EC2"
  type        = string
}

variable "private_subnet_id" {
  description = "ID Private Subnet đặt Private EC2"
  type        = string
}

variable "public_sg_ids" {
  description = "Danh sách Security Group ID cho Public EC2 (để rỗng [] nếu dùng Default SG)"
  type        = list(string)
  default     = []
}

variable "private_sg_ids" {
  description = "Danh sách Security Group ID cho Private EC2 (để rỗng [] nếu dùng Default SG)"
  type        = list(string)
  default     = []
}

variable "nat_gateway_id" {
  description = "ID NAT Gateway để đảm bảo NAT sẵn sàng cho Private EC2"
  type        = string
}

variable "route_dependencies" {
  description = "Danh sách ID route table associations để đảm bảo route đã gắn subnet trước khi tạo EC2"
  type        = list(string)
  default     = []
}