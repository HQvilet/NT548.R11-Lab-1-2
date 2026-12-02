variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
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
  description = "Public IPv4 CIDR allowed to SSH (e.g. 203.0.113.10/32 or 0.0.0.0/0)."
  type        = string
  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "allowed_ssh_cidr must be a valid CIDR block."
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
