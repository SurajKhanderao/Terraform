output "frontend_target_group_arn" { value = aws_lb_target_group.frontend.arn }
output "backend_target_group_arn" { value = aws_lb_target_group.backend.arn }
output "frontend_lb_dns_name" { value = aws_lb.frontend.dns_name }
output "backend_lb_dns_name" { value = aws_lb.backend.dns_name }
