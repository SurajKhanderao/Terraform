# Three-tier AWS Terraform modules

This configuration splits the supplied infrastructure into reusable Terraform modules:

- `vpc`: VPC, subnets, Internet Gateway, Regional NAT Gateway and route tables.
- `security_groups`: Bastion, public ALB, frontend, internal ALB, backend and database SGs.
- `bastion`: Amazon Linux 2023 bastion EC2 instance.
- `load_balancers`: Public and internal ALBs, listeners and target groups.
- `frontend`: Frontend launch template, ASG and CPU target-tracking policy.
- `backend`: Backend launch template, ASG and CPU target-tracking policy.
- `database`: Private RDS MySQL subnet group and DB instance.

## Use

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Replace the sample SSH CIDR with your own public IP `/32`.
3. Set real frontend and backend AMI IDs. These AMIs must already contain the application and its startup configuration.
4. Confirm the subnet CIDRs and AZ names are valid for the selected region.
5. Run `terraform init`, `terraform fmt -recursive`, `terraform validate`, and `terraform plan`.
6. Review the plan before applying.

## Traffic and security design

Internet -> public ALB -> frontend instances -> internal ALB -> backend instances -> RDS MySQL.

- Public ALB accepts HTTP 80 and HTTPS 443. This sample creates only an HTTP listener; add an ACM certificate and HTTPS listener before production use.
- Frontend SG accepts HTTP 80 only from the public ALB SG.
- Internal ALB accepts HTTP 80 only from the frontend SG.
- Backend SG accepts application port 80 only from the internal ALB SG.
- RDS accepts MySQL 3306 only from the backend SG.
- SSH to the bastion is restricted to `bastion_allowed_ssh_cidrs`; frontend/backend SSH is allowed from the bastion SG.

## Important assumptions

- The backend application listens on port 80 and serves `/health`. If it listens on another port, update `backend_app_port` in the security group module and the backend target group/listener design together.
- The frontend responds successfully on `/`.
- The frontend/backend AMIs are supplied by you and must be compatible with the selected region and instance architecture.
- The VPC module uses a Regional NAT Gateway as in the supplied configuration. Confirm that the selected AWS provider version and region support it and review its cost before deployment.
- RDS manages its master password in AWS Secrets Manager. The secret is not printed as a Terraform output.
- RDS deletion protection is enabled and a final snapshot is required. Plan any intentional database deletion carefully.
- No standalone frontend/backend EC2 instances or manual target-group attachments are created; ASGs register their instances with the target groups.

## Existing infrastructure warning

The original resources were declared at the root module. Moving them into child modules changes their Terraform state addresses. Do not apply this refactor directly against an existing state without migration. Use `moved` blocks or carefully planned `terraform state mv` commands, then inspect `terraform plan` and ensure it does not propose unwanted replacement or deletion.
