output "autoscaling_group_name" { value = aws_autoscaling_group.this.name }
output "launch_template_id" { value = aws_launch_template.this.id }
output "autoscaling_policy_arn" { value = aws_autoscaling_policy.cpu_target.arn }
