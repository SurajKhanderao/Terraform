variable "project_name" { type = string }
variable "vpc_id" { type = string }
variable "admin_cidr" {
  type        = string
  description = "Administrator public IP in CIDR notation."
}
variable "lb_ports" { type = list(number) }
variable "frontend_ports" { type = list(number) }
variable "backend_ports" { type = list(number) }
