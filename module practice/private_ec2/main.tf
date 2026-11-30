resource "aws_instance" "private_ec2" {
  
  ami = var.ami_id
    instance_type = var.instance_type
    key_name = var.key

    subnet_id = var.private_subnet_id
    availability_zone = "${var.region}a"
    vpc_security_group_ids = [var.private_security_groups]

    tags = {
      Name = var.private_iname
    }
}






