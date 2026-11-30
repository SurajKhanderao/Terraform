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

#public_ec2
variable "public_iname" {
  type = string
}

#private_ec2

#variable "private_iname" {
#  type = string
#}

variable "subnet_id" {
  type = string
}

variable "security_groups" {
  type = string
}