variable "ec2" {
  default = {
    "dev" = {instance_type = "t3.micro", availability_zone = "eu-west-1a"}
    "test" = {instance_type = "t3.small", availability_zone = "eu-west-1a"} 
    "prod" = {instance_type = "t8i.micro", availability_zone = "eu-west-1a"}
  }
}