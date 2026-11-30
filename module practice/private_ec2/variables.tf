variable "region" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
   type = string
}

variable "key" {
    type = string
  
}


#private_ec2

variable "private_iname" {
  type = string
}

variable "private_subnet_id" {
  type = string
}

variable "private_security_groups" {
  type = string
}