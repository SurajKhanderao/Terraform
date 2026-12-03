
output "vpc_id" {
  value = module.network.vpc_id
}

output "bastion_public_ip" {
  value = module.compute.bastion_public_ip
}

output "frontend_alb_dns_name" {
  value = module.load_balancer.frontend_alb_dns_name
}

output "internal_backend_alb_dns_name" {
  value = module.load_balancer.backend_alb_dns_name
}

output "rds_endpoint" {
  description = "Present only when create_database = true."
  value       = var.create_database ? module.database[0].rds_endpoint : null
}
