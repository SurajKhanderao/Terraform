module "vpc" {
    source = "./vpc"
    region = "eu-west-1"
    vpc_name = "dev_vpc"
    vpc_cidr = "10.0.0.0/16"
    igw_name = "igw"
    public_subnet_cider = "10.0.0.0/24"
    public_subnet_name = "public-subnet-1a"
    private_subnet_cider = "10.0.1.0/24"
    private_subnet_name = "private_subnet-1a"
    nat_name = "nat"
    nat_eip_tag = "nat-eip"
    public_rt_name = "public_rt"
    private_rt_name = "perivate_rt"
    public_sg = "public-sg"
    private_sg = "private-sg"
}

module "public_ec2" {

    source = "./public_ec2"
    region = "eu-west-1"
    ami_id = "ami-04060762724eee84a"
    instance_type = "t3.micro"
    public_iname = "public-ec2"
    key = "Suraj"
    subnet_id = module.vpc.public_subnet_id
    security_groups = module.vpc.public_security_group_id

}

module "private_ec2" {

    source = "./private_ec2"
    region = "eu-west-1"
     ami_id = "ami-04060762724eee84a"
    instance_type = "t3.micro"
    private_iname = "private-ec2"
    key = "Suraj"
    private_subnet_id = module.vpc.private_subnet_id
    private_security_groups = module.vpc.private_security_group_id
}
