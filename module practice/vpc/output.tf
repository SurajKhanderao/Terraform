output "vpc_id" {
  value = aws_vpc.dev_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.public_subnet-1a.id
}

output "private_subnet_id" {

  value = aws_subnet.private_subnet-1a.id
}

output "public_security_group_id" {

    value = aws_security_group.public-sg.id 
}

output "private_security_group_id" {

    value = aws_security_group.private-sg.id     
}
