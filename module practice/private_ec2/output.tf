output "private_ec2_ip" {
    value = aws_instance.private_ec2.private_ip
  
}

output "private_ec2-id" {

    value = aws_instance.private_ec2.id
  
}