resource "aws_vpc" "project_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "project_vpc"
  }
}

#igw
resource "aws_internet_gateway" "project_igw" {
  vpc_id = aws_vpc.project_vpc.id
  tags = {
    Name = "project_igw"
  }
}

resource "aws_subnet" "project_subnets" {
  for_each                = var.subnets
  vpc_id                  = aws_vpc.project_vpc.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = startswith(each.key, "public")
  tags = {
    Name = each.value.Name
  }
}

#Nat 
resource "aws_nat_gateway" "regional_nat" {

  vpc_id            = aws_vpc.project_vpc.id
  availability_mode = "regional"

  tags = {
    Name = "project-nat"
  }
}

resource "aws_route_table" "public-rt" {

  vpc_id = aws_vpc.project_vpc.id
  tags = {
    Name = "public-rt"
  }

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.project_igw.id
  }

}

resource "aws_route_table_association" "public_rt_associate" {
  for_each = {
    for k, v in var.subnets : k => v
    if startswith(k, "public")
  }

  route_table_id = aws_route_table.public-rt.id
  subnet_id      = aws_subnet.project_subnets[each.key].id
}

resource "aws_route_table" "private-rt" {

  vpc_id = aws_vpc.project_vpc.id
  tags = {
    Name = "private-rt"
  }
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.regional_nat.id
  }

}

# Associating all Private-subnets to private-rt

resource "aws_route_table_association" "private_rt_association" {
  for_each = {
    for k, v in var.subnets : k => v
    if startswith(k, "private")
  }

  route_table_id = aws_route_table.private-rt.id
  subnet_id      = aws_subnet.project_subnets[each.key].id
}

#jump_server_sg
resource "aws_security_group" "bastion-sg" {
  vpc_id = aws_vpc.project_vpc.id
  name   = "baston-sg"
  tags = {
    Name = "baston-sg"
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}

#LoadBalncer_sg
resource "aws_security_group" "external-lb-sg" {

  vpc_id = aws_vpc.project_vpc.id
  name   = "external-lb-sg"
  tags = {
    Name = "external-lb-sg"
  }

  dynamic "ingress" {
    for_each = toset(var.lb_ports)
    content {

      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]

    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}



resource "aws_security_group" "frontend_sg" {
  depends_on = [aws_security_group.bastion-sg]
  vpc_id     = aws_vpc.project_vpc.id
  name       = "frontend_sg"
  tags = {
    Name = "frontend_sg"
  }

  dynamic "ingress" {
    for_each = toset(var.frontend_ports)
    content {

      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion-sg.id]

    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "internal-lb-sg" {
  depends_on = [aws_security_group.frontend_sg]
  vpc_id     = aws_vpc.project_vpc.id
  name       = "internal-lb-sg"
  tags = {
    Name = "internal-lb-sg"
  }

  dynamic "ingress" {
    for_each = toset(var.lb_ports)
    content {

      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.frontend_sg.id]

    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}


resource "aws_security_group" "backend_sg" {
  depends_on = [aws_security_group.internal-lb-sg, aws_security_group.frontend_sg]
  vpc_id     = aws_vpc.project_vpc.id
  name       = "backend_sg"
  tags = {
    Name = "backend_sg"
  }

  dynamic "ingress" {
    for_each = toset(var.backend_ports)
    content {
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.frontend_sg.id, aws_security_group.internal-lb-sg.id]
    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "db-sg" {

  vpc_id     = aws_vpc.project_vpc.id
  depends_on = [aws_security_group.backend_sg]
  name       = "db-sg"
  tags = {
    Name = "db-sg"
  }
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.backend_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#jump_server
resource "aws_instance" "bastion_server" {
  ami                         = "ami-04060762724eee84a"
  instance_type               = "t3.micro"
  key_name                    = "Suraj"
  subnet_id                   = aws_subnet.project_subnets["public_subnet_1a"].id
  vpc_security_group_ids      = [aws_security_group.bastion-sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "bastion_server"
  }

}

resource "aws_instance" "frontend_server" {

  ami                    = "ami-04060762724eee84a"
  instance_type          = "t3.micro"
  key_name               = "Suraj"
  subnet_id              = aws_subnet.project_subnets["private_frontend_1a"].id
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]

  tags = {
    Name = "frontend-server"
  }
}


resource "aws_instance" "backend_server" {

  ami                    = "ami-04060762724eee84a"
  instance_type          = "t3.micro"
  key_name               = "Suraj"
  subnet_id              = aws_subnet.project_subnets["private_backend_1a"].id
  vpc_security_group_ids = [aws_security_group.backend_sg.id]
  tags = {
    Name = "backtend-server"
  }
}

#target_group for Frontend
resource "aws_lb_target_group" "frontend_tg" {
  name     = "frontend-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.project_vpc.id

  health_check {
    path                = "/api"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

#targets
resource "aws_lb_target_group_attachment" "frontend_tg_attachment" {
  depends_on       = [aws_instance.frontend_server]
  target_group_arn = aws_lb_target_group.frontend_tg.arn
  target_id        = aws_instance.frontend_server.id
  port             = 80
}


# fontend_lb
resource "aws_lb" "frontend_lb" {
  depends_on         = [aws_security_group.external-lb-sg, aws_instance.frontend_server]
  name               = "frontend-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.external-lb-sg.id]
  subnets            = [aws_subnet.project_subnets["public_subnet_1a"].id, aws_subnet.project_subnets["public_subnet_1b"].id]

  tags = {
    Name = "frontend-lb"
  }
}

#listener for frontend_lb
resource "aws_lb_listener" "frontend_lb_listener" {
    load_balancer_arn = aws_lb.frontend_lb.arn
    port              = "80"
    protocol          = "HTTP"
    
    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.frontend_tg.arn
    }
    }

#backend_target_group
resource "aws_lb_target_group" "backend_tg" {
    name     = "backend-tg"
    port     = 80
    protocol = "HTTP"
    vpc_id   = aws_vpc.project_vpc.id
    
    health_check {
        path                = "/api"
        protocol            = "HTTP"
        matcher             = "200-399"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 2
    }

}

#backend_target_group_attachment
resource "aws_lb_target_group_attachment" "backend_tg_attachment" {
    depends_on       = [aws_instance.backend_server]
    target_group_arn = aws_lb_target_group.backend_tg.arn
    target_id        = aws_instance.backend_server.id
    port             = 80
}

#backend_lb
resource "aws_lb" "backend_lb" {
    depends_on         = [aws_security_group.internal-lb-sg, aws_instance.backend_server]
    name               = "backend-lb"
    internal           = true
    load_balancer_type = "application"
    security_groups    = [aws_security_group.internal-lb-sg.id]
    subnets            = [aws_subnet.project_subnets["private_frontend_1a"].id, aws_subnet.project_subnets["private_frontend_1b"].id]

    tags = {
        Name = "backend-lb"
    }
}

#backend_lb_listener
resource "aws_lb_listener" "backend_lb_listener" {
    load_balancer_arn = aws_lb.backend_lb.arn
    port              = "80"
    protocol          = "HTTP"
    
    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.backend_tg.arn
    }
}


# resource "aws_db_subnet_group" "rds_subnet_group" {

#   subnet_ids = [aws_subnet.project_subnets["private_db_1a"].id,
#   aws_subnet.project_subnets["private_db_1b"].id]

#   name = "rds_subnet_group"
#   tags = {
#     Name = "rds_subnet_group"
#   }

# }


# resource "aws_db_instance" "rds_db" {

#   identifier     = "test-instance"
#   engine         = "mysql"
#   engine_version = "8.0"

#   instance_class    = "db.t4g.micro"
#   allocated_storage = 20
#   storage_type      = "gp2"
#   storage_encrypted = true

#   db_name  = "test_db"
#   username = "suraj"
#   password = "Suraj123"
#   # manage_master_user_password = true

#   port = "3306"

#   db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
#   vpc_security_group_ids = [aws_security_group.db-sg.id]
#   publicly_accessible    = false

#   multi_az = false

#   skip_final_snapshot = true

#   tags = {
#     Name = "test_db"
#   }
# }

resource "null_resource" "backend_init" {

  depends_on = [
    aws_instance.bastion_server,
    aws_instance.frontend_server,
    aws_instance.backend_server
  ]

  connection {
    type        = "ssh"
    user        = "ec2-user"
    host        = aws_instance.frontend_server.private_ip
    private_key = file(pathexpand("~/Desktop/keys/Suraj.pem"))

    bastion_host        = aws_instance.bastion_server.public_ip
    bastion_user        = "ec2-user"
    bastion_private_key = file(pathexpand("~/Desktop/keys/Suraj.pem"))

    timeout = "5m"
  }

  #   provisioner "file" {
  #     source      = "${path.module}/init.sql"
  #     destination = "/home/ec2-user/init.sql"
  #   }

  provisioner "remote-exec" {
    inline = [
      "sudo dnf install -y nginx",
      "sudo systemctl start nginx",
      "sudo systemctl enable nginx"
    ]
  }
}


