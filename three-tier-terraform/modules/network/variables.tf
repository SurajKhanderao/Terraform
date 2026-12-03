variable "project_name" { type = string }
variable "vpc_cidr" { type = string }
variable "subnets" {
  type = map(object({
    cidr_block        = string
    availability_zone = string
    Name              = string
  }))
}
