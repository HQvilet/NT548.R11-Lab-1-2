resource "aws_default_security_group" "this" {
  vpc_id = var.vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, { Name = "${var.name}-default-sg" })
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
