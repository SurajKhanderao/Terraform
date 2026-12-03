resource "aws_instance" "ec2" {
  
  count = length(var.iname)
  ami = "ami-04060762724eee84a"
  instance_type = var.instance_type[count.index]
  tags = {
    Name = var.iname[count.index]
  }
}