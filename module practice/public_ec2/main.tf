
#Public_ec2
resource "aws_instance" "baston" {

    ami = var.ami_id
    instance_type = var.instance_type
    key_name = var.key

    subnet_id = var.subnet_id
    availability_zone = "${var.region}a"
    vpc_security_group_ids = [var.security_groups]
    associate_public_ip_address = true

    tags = {
        Name = var.public_iname
    }

}
