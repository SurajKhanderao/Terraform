
variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Prefix used for resource names."
  type        = string
  default     = "three-tier"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnets" {
  description = "Subnet map. Keys must retain the public_*, private_frontend_*, private_backend_* and private_db_* naming convention."
  type = map(object({
    cidr_block        = string
    availability_zone = string
    Name              = string
  }))
}

variable "key_name" {
  description = "Existing EC2 key pair name."
  type        = string
  default     = "Suraj"
}

variable "bastion_allowed_ssh_cidrs" {
  description = "Public IP ranges allowed to SSH to the bastion. Use your public IP with /32."
  type        = list(string)
}

variable "frontend_ami_id" {
  description = "AMI ID containing the configured frontend application."
  type        = string
}

variable "backend_ami_id" {
  description = "AMI ID containing the configured backend application."
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "frontend_min_size" {
  type    = number
  default = 1
}

variable "frontend_desired_capacity" {
  type    = number
  default = 1
}

variable "frontend_max_size" {
  type    = number
  default = 5
}

variable "backend_min_size" {
  type    = number
  default = 1
}

variable "backend_desired_capacity" {
  type    = number
  default = 1
}

variable "backend_max_size" {
  type    = number
  default = 5
}

variable "frontend_cpu_target" {
  type    = number
  default = 20
}

variable "backend_cpu_target" {
  type    = number
  default = 20
}

variable "db_name" {
  type    = string
  default = "test_db"
}

variable "db_username" {
  type    = string
  default = "suraj"
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_engine_version" {
  description = "Optional MySQL engine version. Null lets AWS choose its default."
  type        = string
  default     = null
}
