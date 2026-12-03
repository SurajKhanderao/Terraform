
# Three-tier AWS Terraform project

This project is split into five infrastructure modules. SSH/NGINX setup is deliberately kept in the root `provisioning.tf` file, outside those five modules.

## Folder structure

```text
three-tier-terraform/
├── modules/
│   ├── network/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── security-groups/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── load-balancer/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── database/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── main.tf
├── provisioning.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── versions.tf
├── terraform.tfvars.example
└── README.md
```

## Before applying

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `admin_cidr` to your current public IP with `/32`.
3. Confirm `ami_id` is valid in the selected region and supports `ec2-user` and `dnf`.
4. Confirm the EC2 key pair named `Suraj` exists in the selected AWS region and that the local PEM path is correct.
5. Review the regional NAT Gateway configuration against the AWS provider version and region features available in your account.
6. Run `terraform init`, `terraform fmt -recursive`, `terraform validate`, and `terraform plan`.

## Optional RDS

RDS is disabled by default because it was commented out in the supplied configuration. To enable it, set `create_database = true` and set `TF_VAR_db_password` in your shell. The password is sensitive and should not be committed to source control.

## Important design notes

- Bastion SSH is restricted to `admin_cidr`; do not use `0.0.0.0/0` for SSH.
- Frontend application traffic is allowed from the public ALB security group; SSH is separately allowed from the bastion security group.
- Backend application traffic is allowed from the internal ALB security group; SSH is separately allowed from the bastion security group.
- Database TCP/3306 is allowed only from the backend security group.
- Frontend health check is `/` because the provisioning step installs the default NGINX service. Change it when you deploy your actual frontend application.
- Backend health check remains `/api`, matching the source configuration. The supplied code does not install or start a backend application, so that target will remain unhealthy until an application responds successfully on port 80 at `/api`.
- The original RDS block was commented out. This version keeps RDS optional and uses a password variable instead of embedding the sample password.
- The original `null_resource` connected to the frontend instance through the bastion and installed NGINX. That behavior is retained in `provisioning.tf`. It does not configure the backend application.
- The ALB subnet and target group settings are retained conceptually from the supplied source. Validate the final subnet/AZ design for your account before applying.
