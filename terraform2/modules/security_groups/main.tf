resource "aws_security_group" "public_ec2" {
  name        = "${var.project_name}-public-ec2-sg"
  description = "Allow SSH (22) from specific IP to Public EC2"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-public-ec2-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "public_ssh" {
  count = var.enable_public_ssh ? 1 : 0

  security_group_id = aws_security_group.public_ec2.id
  description       = "SSH from allowed CIDR"
  cidr_ipv4         = var.allowed_ssh_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_security_group" "private_ec2" {
  name        = "${var.project_name}-private-ec2-sg"
  description = "Allow traffic only from Public EC2 Security Group"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound traffic via NAT Gateway"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-private-ec2-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "private_from_public" {
  for_each = toset([for p in var.private_allowed_ports : tostring(p)])

  security_group_id            = aws_security_group.private_ec2.id
  description                  = "Allow TCP port ${each.value} from Public EC2 SG"
  referenced_security_group_id = aws_security_group.public_ec2.id
  from_port                    = tonumber(each.value)
  to_port                      = tonumber(each.value)
  ip_protocol                  = "tcp"
}