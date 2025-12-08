#!/bin/sh 

aptitude update && aptitude upgrade -y

apt install nginx -y 

systemctl enable nginx 

systemctl start nginx
