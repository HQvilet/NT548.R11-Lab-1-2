resource "aws_instance" "public" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  key_name                    = var.key_name
  vpc_security_group_ids      = length(var.public_sg_ids) > 0 ? var.public_sg_ids : null
  associate_public_ip_address = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "${var.project_name}-public-ec2"
    Role = "Public"
  }

  depends_on = [var.route_dependencies]
}

resource "aws_instance" "private" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.private_subnet_id
  key_name                    = var.key_name
  vpc_security_group_ids      = length(var.private_sg_ids) > 0 ? var.private_sg_ids : null
  associate_public_ip_address = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "${var.project_name}-private-ec2"
    Role = "Private"
  }

  depends_on = [
    var.nat_gateway_id,
    var.route_dependencies
  ]
}