#map type varibale for for_each loop passing cidr_block and availability_zone and tags for public and private subnets

variable "subnets" {
  default = {
    "public_subnet_1a"    = { cidr_block = "10.0.1.0/24", availability_zone = "eu-west-1a", Name = "public_subnet_1a" },
    "public_subnet_1b"    = { cidr_block = "10.0.2.0/24", availability_zone = "eu-west-1b", Name = "public_subnet_1b" },
    "private_frontend_1a" = { cidr_block = "10.0.3.0/24", availability_zone = "eu-west-1a", Name = "private_frontend_1a" },
    "private_frontend_1b" = { cidr_block = "10.0.4.0/24", availability_zone = "eu-west-1b", Name = "private_frontend_1b" },
    "private_backend_1a"  = { cidr_block = "10.0.5.0/24", availability_zone = "eu-west-1a", Name = "private_backend_1a" },
    "private_backend_1b"  = { cidr_block = "10.0.6.0/24", availability_zone = "eu-west-1b", Name = "private_backend_1b" },
    "private_db_1a"       = { cidr_block = "10.0.7.0/24", availability_zone = "eu-west-1a", Name = "private_db_1a" },
    "private_db_1b"       = { cidr_block = "10.0.8.0/24", availability_zone = "eu-west-1b", Name = "private_db_1b" }
  }
}

variable "frontend_ports" {
  type    = list(any)
  default = [22, 80, 443]
}

variable "backend_ports" {
  type    = list(any)
  default = [22, 80, 443, 5000]
}

variable "lb_ports" {
  type    = list(any)
  default = [80, 443]
}