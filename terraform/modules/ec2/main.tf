data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "public" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.public_security_group_id]
  associate_public_ip_address = true
  key_name                    = var.key_name
  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }
  tags = merge(var.tags, { Name = "${var.name}-public-ec2" })
}

resource "aws_instance" "private" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [var.private_security_group_id]
  associate_public_ip_address = false
  key_name                    = var.key_name
  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }
  tags = merge(var.tags, { Name = "${var.name}-private-ec2" })
}
