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


# Create intern server that cannot be accessed publicly (via internet)
resource "hcloud_server" "intern" {
  name         = "intern"
  image        =  "debian-13"
  server_type  =  "cx23"
  location  = "hel1"
  user_data    = local_file.user_data.content # file(gen/cloud-template.yml)
  public_net {
    ipv4_enabled = false
    ipv6_enabled = false
  }
  network {
    network_id = hcloud_network.privateNet.id
    ip         = "10.0.1.30"
  }
}

# old setup: primary ip!! necessary for second server "gateway"
# resource "hcloud_primary_ip" "main" {
#   name        = "primary_ip_test"
#   type          = "ipv4"
#   assignee_type = "server"
#   assignee_id = hcloud_server.gateway.id
#   auto_delete   = true
# }

# gateway server 
resource "hcloud_server" "gateway" {
  name         = "gateway"
  image        = "debian-13"
  server_type  = "cx23"
  location  = "hel1"
  user_data    = local_file.user_data.content # access to ssh keys
  firewall_ids =  [hcloud_firewall.sshFw.id]
  
  network {
    network_id = hcloud_network.privateNet.id
    ip         = "10.0.1.20"
  }
  public_net {
    ipv4_enabled = true
    ipv6_enabled = true
  }
}


# private subnet
resource "hcloud_network" "privateNet" {
  name     = "Private network"
  ip_range = "10.0.0.0/8"
}

resource "hcloud_network_subnet" "privateSubnet" {
  network_id   = hcloud_network.privateNet.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.1.0/24"
}

module "createSshKnownHosts" {
  source = "../modules/SshKnownHosts"
  loginUsername        = var.devopsUsername
  serverNameOrIp       = hcloud_server.gateway.ipv4_address
  serverHostPublicKey  = tls_private_key.host.public_key_openssh
}