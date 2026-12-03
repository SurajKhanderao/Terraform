# Separate host configuration: SSH through the bastion and install NGINX on the frontend.
resource "null_resource" "frontend_nginx" {
  triggers = {
    instance_id = module.compute.frontend_instance_id
  }

  connection {
    type                = "ssh"
    user                = "ec2-user"
    host                = module.compute.frontend_private_ip
    private_key         = file(pathexpand(var.ssh_private_key_path))
    bastion_host        = module.compute.bastion_public_ip
    bastion_user        = "ec2-user"
    bastion_private_key = file(pathexpand(var.ssh_private_key_path))
    timeout             = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo dnf install -y nginx",
      "sudo systemctl enable --now nginx",
      "sudo systemctl is-active nginx"
    ]
  }

  depends_on = [module.compute]
}
