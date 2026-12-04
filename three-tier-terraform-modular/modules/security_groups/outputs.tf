output "bastion_sg_id" { value = aws_security_group.bastion.id }
output "external_lb_sg_id" { value = aws_security_group.external_lb.id }
output "frontend_sg_id" { value = aws_security_group.frontend.id }
output "internal_lb_sg_id" { value = aws_security_group.internal_lb.id }
output "backend_sg_id" { value = aws_security_group.backend.id }
output "db_sg_id" { value = aws_security_group.database.id }
