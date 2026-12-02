data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_security_group" "public" {
  name_prefix = "${var.name}-public-"
  description = "SSH only from trusted administrator"
  vpc_id      = var.vpc_id
  ingress {
    description = "SSH from trusted administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }
  egress {
    description = "Outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, { Name = "${var.name}-public-ec2-sg" })
}

resource "aws_security_group" "private" {
  name_prefix = "${var.name}-private-"
  description = "SSH only from public EC2 SG"
  vpc_id      = var.vpc_id
  ingress {
    description     = "SSH from public EC2"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }
  egress {
    description = "Outbound via NAT"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, { Name = "${var.name}-private-ec2-sg" })
}

resource "aws_instance" "public" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.public.id]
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
  vpc_security_group_ids      = [aws_security_group.private.id]
  associate_public_ip_address = false
  key_name                    = var.key_name
  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }
  tags = merge(var.tags, { Name = "${var.name}-private-ec2" })
}
