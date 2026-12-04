output "vpc_id" { value = aws_vpc.this.id }
output "subnet_ids" {
  value = { for key, subnet in aws_subnet.this : key => subnet.id }
}
output "availability_zones" {
  value = { for key, subnet in aws_subnet.this : key => subnet.availability_zone }
}
