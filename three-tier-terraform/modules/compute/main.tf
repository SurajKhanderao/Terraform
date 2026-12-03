resource "aws_instance" "bastion" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.bastion_subnet_id
  vpc_security_group_ids      = [var.bastion_sg_id]
  associate_public_ip_address = true
  tags = { Name = "${var.project_name}-bastion" }
}

resource "aws_instance" "frontend" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.frontend_subnet_id
  vpc_security_group_ids = [var.frontend_sg_id]
  tags = { Name = "${var.project_name}-frontend" }
}

resource "aws_instance" "backend" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.backend_subnet_id
  vpc_security_group_ids = [var.backend_sg_id]
  tags = { Name = "${var.project_name}-backend" }
}
