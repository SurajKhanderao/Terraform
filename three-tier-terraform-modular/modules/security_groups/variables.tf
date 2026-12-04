variable "vpc_id" { type = string }
variable "project_name" { type = string }
variable "bastion_allowed_ssh_cidrs" { type = list(string) }
variable "backend_app_port" {
  type    = number
  default = 80
}
