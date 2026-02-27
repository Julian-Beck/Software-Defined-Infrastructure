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
     #volume01Id = hcloud_volume.volume01.id # !
     volumename = hcloud_volume.volume01.name # !
     device = hcloud_volume.volume01.linux_device # !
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
  location  = "hel1" # !
  user_data    = local_file.user_data.content # file(gen/cloud-template.yml)
  firewall_ids =  [hcloud_firewall.sshFw.id]
}

# Create a volume
resource "hcloud_volume" "volume01" {
  name      = "volume1"
  location = "hel1"
  size      = 10
  automount = false # set to false
  format    = "xfs"
  # server id not necessary anymore!
}

# attachement for volume !
resource "hcloud_volume_attachment" "main" {
  volume_id=hcloud_volume.volume01.id
  server_id=hcloud_server.mainServer.id  
}

module "HostMetaData" {
  source       = "../modules/HostMetaData"
  name         = hcloud_server.mainServer.name
  ipv4_address = hcloud_server.mainServer.ipv4_address
  ipv6_address = hcloud_server.mainServer.ipv6_address
  location = hcloud_server.mainServer.location
  volume_linuxdevice = hcloud_volume.volume01.linux_device
}


module "createSshKnownHosts" {
  source = "../modules/SshKnownHosts"
  loginUsername        = var.devopsUsername
  serverNameOrIp       = hcloud_server.mainServer.ipv4_address
  serverHostPublicKey  = tls_private_key.host.public_key_openssh
}