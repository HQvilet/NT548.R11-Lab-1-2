variable "name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_id" { type = string }
variable "private_subnet_id" { type = string }
variable "allowed_ssh_cidr" { type = string }
variable "key_name" {
  type     = string
  default  = null
  nullable = true
}
variable "instance_type" { type = string }
variable "tags" { type = map(string) }
