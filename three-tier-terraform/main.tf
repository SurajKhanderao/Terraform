
module "network" {
  source       = "./modules/network"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  subnets      = var.subnets
}

module "security_groups" {
  source         = "./modules/security-groups"
  project_name   = var.project_name
  vpc_id         = module.network.vpc_id
  admin_cidr     = var.admin_cidr
  lb_ports       = var.lb_ports
  frontend_ports = var.frontend_ports
  backend_ports  = var.backend_ports
}

module "compute" {
  source              = "./modules/compute"
  project_name        = var.project_name
  ami_id              = var.ami_id
  instance_type       = var.instance_type
  key_name            = var.key_name
  bastion_subnet_id   = module.network.subnet_ids["public_subnet_1a"]
  frontend_subnet_id  = module.network.subnet_ids["private_frontend_1a"]
  backend_subnet_id   = module.network.subnet_ids["private_backend_1a"]
  bastion_sg_id       = module.security_groups.bastion_sg_id
  frontend_sg_id      = module.security_groups.frontend_sg_id
  backend_sg_id       = module.security_groups.backend_sg_id
}

module "load_balancer" {
  source                 = "./modules/load-balancer"
  project_name           = var.project_name
  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = [module.network.subnet_ids["public_subnet_1a"], module.network.subnet_ids["public_subnet_1b"]]
  frontend_private_ip    = module.compute.frontend_private_ip
  frontend_instance_id   = module.compute.frontend_instance_id
  frontend_lb_sg_id      = module.security_groups.external_lb_sg_id
  internal_lb_sg_id      = module.security_groups.internal_lb_sg_id
  frontend_target_port   = 80
  frontend_health_path   = "/"
  backend_subnet_ids     = [module.network.subnet_ids["private_frontend_1a"], module.network.subnet_ids["private_frontend_1b"]]
  backend_instance_id    = module.compute.backend_instance_id
  backend_target_port    = 80
  backend_health_path    = "/api"

  # Ensure NGINX is installed before registering/serving the frontend target.
  depends_on = [null_resource.frontend_nginx]
}

module "database" {
  count                  = var.create_database ? 1 : 0
  source                 = "./modules/database"
  project_name           = var.project_name
  subnet_ids             = [module.network.subnet_ids["private_db_1a"], module.network.subnet_ids["private_db_1b"]]
  db_security_group_id   = module.security_groups.db_sg_id
  db_name                = var.db_name
  db_username            = var.db_username
  db_password            = var.db_password
}
