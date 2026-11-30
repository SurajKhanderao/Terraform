output "public_ip" {
   value = module.public_ec2.baston_ip
}

output "baston_id" {

    value = module.public_ec2.baston_id
  
}

output "private_ec2_private_ip" {

    value = module.private_ec2.private_ec2_ip
  
}

output "private_ec2_private_id" {

    value = module.private_ec2.private_ec2-id
  
}
