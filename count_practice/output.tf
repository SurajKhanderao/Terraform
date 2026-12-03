output "tags" {
    value = [aws_instance.ec2[*].tags.Name, aws_instance.ec2[*].public_ip]
}