variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}
variable "project_name" {
  type    = string
  default = "secure-vpc-lab"
}
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "availability_zone" {
  type     = string
  default  = null
  nullable = true
}
variable "public_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}
variable "private_subnet_cidr" {
  type    = string
  default = "10.0.2.0/24"
}
variable "allowed_ssh_cidr" {
  description = "Trusted public IPv4 CIDR, e.g. 203.0.113.10/32."
  type        = string
  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0)) && !contains(["0.0.0.0/0", "::/0"], var.allowed_ssh_cidr)
    error_message = "allowed_ssh_cidr must be valid and must not allow the entire Internet."
  }
}
variable "key_name" {
  type     = string
  default  = null
  nullable = true
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "tags" {
  type    = map(string)
  default = {}
}
