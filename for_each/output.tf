output "all" {
  value = {for k, v in aws_instance.ec2 : k => v.id}
}

output "tags" {
  value = {for k, v in aws_instance.ec2 : k => v.tags.Name}
}