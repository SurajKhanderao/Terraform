
output "vpc_id" {
  value = module.vpc.vpc_id
}

output "subnet_ids" {
  value = module.vpc.subnet_ids
}

output "bastion_public_ip" {
  value = module.bastion.public_ip
}

output "frontend_load_balancer_dns" {
  value = module.load_balancers.frontend_lb_dns_name
}

output "backend_internal_load_balancer_dns" {
  value = module.load_balancers.backend_lb_dns_name
}

output "rds_endpoint" {
  value = module.database.db_endpoint
}
