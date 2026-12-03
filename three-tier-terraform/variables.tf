
variable "aws_region" {
  description = "AWS region for the deployment."
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  type    = string
  default = "three-tier"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnets" {
  description = "Subnet definitions. Keys must match the names used by the root module."
  type = map(object({
    cidr_block        = string
    availability_zone = string
    Name              = string
  }))
  default = {
    public_subnet_1a = {
      cidr_block = "10.0.1.0/24"
      availability_zone = "eu-west-1a"
      Name = "public-subnet-1a"
    }
    public_subnet_1b = {
      cidr_block = "10.0.2.0/24"
      availability_zone = "eu-west-1b"
      Name = "public-subnet-1b"
    }
    private_frontend_1a = {
      cidr_block = "10.0.11.0/24"
      availability_zone = "eu-west-1a"
      Name = "private-frontend-1a"
    }
    private_frontend_1b = {
      cidr_block = "10.0.12.0/24"
      availability_zone = "eu-west-1b"
      Name = "private-frontend-1b"
    }
    private_backend_1a = {
      cidr_block = "10.0.21.0/24"
      availability_zone = "eu-west-1a"
      Name = "private-backend-1a"
    }
    private_backend_1b = {
      cidr_block = "10.0.22.0/24"
      availability_zone = "eu-west-1b"
      Name = "private-backend-1b"
    }
    private_db_1a = {
      cidr_block = "10.0.31.0/24"
      availability_zone = "eu-west-1a"
      Name = "private-db-1a"
    }
    private_db_1b = {
      cidr_block = "10.0.32.0/24"
      availability_zone = "eu-west-1b"
      Name = "private-db-1b"
    }
  }
}

variable "ami_id" {
  description = "AMI compatible with the ec2-user account and dnf commands used by provisioning."
  type        = string
  default     = "ami-04060762724eee84a"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "key_name" {
  type    = string
  default = "Suraj"
}

variable "ssh_private_key_path" {
  description = "Local path to the private key matching key_name."
  type        = string
  default     = "~/Desktop/keys/Suraj.pem"
}

variable "admin_cidr" {
  description = "Your public IP in CIDR notation, for example 203.0.113.10/32. Do not leave SSH open to the world."
  type        = string
}

variable "lb_ports" {
  type    = list(number)
  default = [80]
}

variable "frontend_ports" {
  description = "Application ports accepted by the frontend instance from the public ALB."
  type        = list(number)
  default     = [80]
}

variable "backend_ports" {
  description = "Application ports accepted by backend instances from the internal ALB."
  type        = list(number)
  default     = [80]
}

variable "create_database" {
  description = "Set true to create the optional RDS MySQL database."
  type        = bool
  default     = false
}

variable "db_name" {
  type    = string
  default = "test_db"
}

variable "db_username" {
  type    = string
  default = "suraj"
}

variable "db_password" {
  description = "Set through TF_VAR_db_password or a secret-management workflow; never commit it."
  type        = string
  sensitive   = true
  default     = null
}
