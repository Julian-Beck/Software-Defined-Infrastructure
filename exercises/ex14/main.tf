# Define Hetzner cloud provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
  required_version = ">= 0.13"
}

# Configure the Hetzner Cloud API token
provider "hcloud" {
  token = var.hcloud_token
}

#SSH-Key:
resource "hcloud_ssh_key" "loginUser1" {
  name       = "se109@hdm-stuttgart.de"
  public_key = file("../ssh/id_ed25519.pub")
}

#SSH-Key:
resource "hcloud_ssh_key" "loginUser2" {
  name       = "jb321@hdm-stuttgart.de"
  public_key = file("../ssh/id_ed25519_infra.pub")
}

#Firewall:
resource "hcloud_firewall" "sshFw" {
  name = "ssh-firewall"
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}

# Create a server
resource "hcloud_server" "mainServer" {
  name         = "main-server"
  image        =  "debian-13"
  server_type  =  "cx23"  
  user_data    = file("init.sh") #Automatic Nginx Instalation"
  firewall_ids =  [hcloud_firewall.sshFw.id]
  ssh_keys = [hcloud_ssh_key.loginUser1.id, hcloud_ssh_key.loginUser2.id]
}
