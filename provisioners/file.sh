#!/bin/bash                    
"sudo dnf install mariadb105 -y",
"sudo yum install httpd -y ",
"echo '<h1>Hello from Suraj</h1>' | sudo tee /var/www/html/index.html",
"sudo systemctl enable --now httpd",
"sudo systemctl restart httpd"
                   
                   