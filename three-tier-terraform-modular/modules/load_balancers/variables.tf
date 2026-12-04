variable "project_name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "private_frontend_subnet_ids" { type = list(string) }
variable "external_lb_sg_id" { type = string }
variable "internal_lb_sg_id" { type = string }
