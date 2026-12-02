resource "aws_key_pair" "test_key" {

  key_name   = "test"
  public_key = file("~/.ssh/my-terraform-key.pub")
}


resource "aws_instance" "test" {

  ami           = "ami-04060762724eee84a"
  instance_type = "t3.micro"
  key_name      = aws_key_pair.test_key.key_name
  tags = {
    Name = "test_instance"
  }

  #   provisioner "local-exec" {
  #     command = "rm -rf demofile"
  #   }

  #   provisioner "file" {
  #     source      = "file.txt"
  #     destination = "/home/ec2-user/file.txt"

  #   }

  #   provisioner "remote-exec" {
  #     inline = ["sudo yum install httpd -y ",
  #       "echo '<h1>Hello from Suraj</h1>' | sudo tee /var/www/html/index.html",
  #       "sudo systemctl enable --now httpd",
  #       "sudo systemctl restart httpd"
  #     ]
  #   }

}

resource "null_resource" "provisioners" {
  provisioner "remote-exec" {

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file("~/.ssh/my-terraform-key.pem")
      host        = aws_instance.test.public_ip
    }

    inline = ["sudo dnf install mariadb105 -y",
      "sudo yum install httpd -y ",
      "echo '<h1>Hello from Terraform</h1>' | sudo tee /var/www/html/index.html",
      "sudo systemctl enable --now httpd",
      "sudo systemctl restart httpd"
    ]

  }

  triggers = {
    always_run = timestamp()
  }

}