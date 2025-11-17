#!/bin/sh 

aptitude update && aptitude -y 

upgrade apt install nginx -y 

systemctl enable nginx 

systemctl start nginx
