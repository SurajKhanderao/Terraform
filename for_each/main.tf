resource "aws_instance" "ec2" {
  
  for_each = var.ec2
  ami = "ami-04060762724eee84a"
  instance_type = each.value.instance_type
  availability_zone = each.value.availability_zone
  tags = {
    Name = each.key
  }
}