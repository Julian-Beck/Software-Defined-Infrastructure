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

#SSH-Keys:
resource "hcloud_ssh_key" "loginUserSonja" {
  name       = "se109@hdm-stuttgart.de"
  public_key = file("../ssh/id_ed25519_sonja.pub")
}

resource "hcloud_ssh_key" "loginUserJulian" {
  name       = "jb321@hdm-stuttgart.de"
  public_key = file("../ssh/id_ed25519_julian.pub")
}

resource "hcloud_ssh_key" "loginUserGoik" {
  name       = "goik@hdm-stuttgart.de"
  public_key = file("../ssh/id_ed25519_goik.pub")
}

#private SSH-Key Server
resource "tls_private_key" "host" {
  algorithm   = "ED25519"
}

resource "local_file" "user_data" {
  content  = templatefile("template/cloud-template.yml", {
     host_ed25519_private = tls_private_key.host.private_key_openssh
     host_ed25519_public  = tls_private_key.host.public_key_openssh
     devopsUsername       = var.devopsUsername
     public_ssh_user1 = hcloud_ssh_key.loginUserSonja.public_key
     public_ssh_user2 = hcloud_ssh_key.loginUserJulian.public_key
     public_ssh_user3 = hcloud_ssh_key.loginUserGoik.public_key
     })
     filename = "gen/cloud-template.yml"
}



# Firewall:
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
  user_data    = local_file.user_data.content # file(gen/cloud-template.yml)
  firewall_ids =  [hcloud_firewall.sshFw.id]
}

module "HostMetaData" {
  source       = "../modules/HostMetaData"
  name         = hcloud_server.mainServer.name
  ipv4_address = hcloud_server.mainServer.ipv4_address
  ipv6_address = hcloud_server.mainServer.ipv6_address
  location = hcloud_server.mainServer.location
}

resource "local_file" "known_hosts" {
  content = join(" "
    ,[ hcloud_server.mainServer.ipv4_address
    , tls_private_key.host.public_key_openssh ]
  )
  filename        = "../gen/known_hosts"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  content = templatefile("template/ssh-template.sh", {
    devopsUsername = var.devopsUsername,
    ip = hcloud_server.mainServer.ipv4_address
  })
  filename        = "../bin/ssh.sh"
}

resource "local_file" "scp_script" {
  content = templatefile("template/scp-template.sh", {
    devopsUsername = var.devopsUsername,
    ip = hcloud_server.mainServer.ipv4_address
  })
  filename        = "../bin/scp.sh"
} 