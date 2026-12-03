variable "instance_type" {
    type = list(string)
    default = [ "t3.micro","t3.small", "t8i.micro" ]
}

variable "iname" {
   type = list(string)
  default = ["dev", "test", "prod"]
}