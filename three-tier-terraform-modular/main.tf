
module "vpc" {
  source     = "./modules/vpc"
  vpc_cidr   = var.vpc_cidr
  project_name = var.project_name
  subnets    = var.subnets
}

module "security_groups" {
  source                    = "./modules/security_groups"
  vpc_id                    = module.vpc.vpc_id
  project_name              = var.project_name
  bastion_allowed_ssh_cidrs = var.bastion_allowed_ssh_cidrs
}

module "bastion" {
  source        = "./modules/bastion"
  project_name  = var.project_name
  subnet_id     = module.vpc.subnet_ids["public_subnet_1a"]
  security_group_id = module.security_groups.bastion_sg_id
  key_name      = var.key_name
}

module "load_balancers" {
  source                    = "./modules/load_balancers"
  project_name              = var.project_name
  vpc_id                    = module.vpc.vpc_id
  public_subnet_ids         = [module.vpc.subnet_ids["public_subnet_1a"], module.vpc.subnet_ids["public_subnet_1b"]]
  private_frontend_subnet_ids = [module.vpc.subnet_ids["private_frontend_1a"], module.vpc.subnet_ids["private_frontend_1b"]]
  external_lb_sg_id         = module.security_groups.external_lb_sg_id
  internal_lb_sg_id         = module.security_groups.internal_lb_sg_id
}

module "frontend" {
  source             = "./modules/frontend"
  project_name       = var.project_name
  ami_id             = var.frontend_ami_id
  instance_type      = var.instance_type
  key_name           = var.key_name
  subnet_ids         = [module.vpc.subnet_ids["private_frontend_1a"], module.vpc.subnet_ids["private_frontend_1b"]]
  security_group_id  = module.security_groups.frontend_sg_id
  target_group_arn   = module.load_balancers.frontend_target_group_arn
  min_size           = var.frontend_min_size
  desired_capacity   = var.frontend_desired_capacity
  max_size           = var.frontend_max_size
  cpu_target         = var.frontend_cpu_target
}

module "backend" {
  source             = "./modules/backend"
  project_name       = var.project_name
  ami_id             = var.backend_ami_id
  instance_type      = var.instance_type
  key_name           = var.key_name
  subnet_ids         = [module.vpc.subnet_ids["private_backend_1a"], module.vpc.subnet_ids["private_backend_1b"]]
  security_group_id  = module.security_groups.backend_sg_id
  target_group_arn   = module.load_balancers.backend_target_group_arn
  min_size           = var.backend_min_size
  desired_capacity   = var.backend_desired_capacity
  max_size           = var.backend_max_size
  cpu_target         = var.backend_cpu_target
}

module "database" {
  source              = "./modules/database"
  project_name        = var.project_name
  subnet_ids          = [module.vpc.subnet_ids["private_db_1a"], module.vpc.subnet_ids["private_db_1b"]]
  security_group_id   = module.security_groups.db_sg_id
  db_name             = var.db_name
  db_username         = var.db_username
  db_instance_class   = var.db_instance_class
  allocated_storage   = var.db_allocated_storage
  engine_version      = var.db_engine_version
}
