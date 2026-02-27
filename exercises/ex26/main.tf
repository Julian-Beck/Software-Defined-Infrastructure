# Define Hetzner cloud provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
    dns = {
      source = "hashicorp/dns"
    }
  }
  required_version = ">= 0.13"
}

# Configure the Hetzner Cloud API token
provider "hcloud" {
  token = var.hcloud_token
}

locals {
  basePath = "../ex25/gen"
  certificatePem = file("${local.basePath}/certificate.pem")
  privatePem = file("${local.basePath}/private.pem")
  privateSsh = file("${local.basePath}/ssh_key")
  publicSsh = file("${local.basePath}/ssh_key.pub")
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

resource "local_file" "user_data" {
  content  = templatefile("template/cloud-template.yml", {
     host_ed25519_private = local.privateSsh
     host_ed25519_public  = local.publicSsh
     devopsUsername       = var.devopsUsername
     public_ssh_user1 = hcloud_ssh_key.loginUserSonja.public_key
     public_ssh_user2 = hcloud_ssh_key.loginUserJulian.public_key
     public_ssh_user3 = hcloud_ssh_key.loginUserGoik.public_key
     cert_pem = local.certificatePem
     private_pem = local.privatePem
     })
     filename = "../gen/cloud-template.yml"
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
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "443"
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


provider "dns" {
  update {
    server        = "ns1.hdm-stuttgart.cloud"
    key_name      = "g8.key."  # Corresponding to group 8
    key_algorithm = "hmac-sha512"
    key_secret    = var.dns_secret 
  }
}

resource "dns_a_record_set" "MainRecord" {
  zone = "${var.dnsZone}."
  name = var.serverName
  addresses = [hcloud_server.mainServer.ipv4_address]
  ttl = 10
}

resource "dns_a_record_set" "BaseRecord" {
  zone = "${var.dnsZone}."
  addresses = [hcloud_server.mainServer.ipv4_address]
  ttl = 10
}

resource "dns_cname_record" "AliasCnames" {
  count = length(var.serverAliases)
  
  zone = "${var.dnsZone}."

  name = var.serverAliases[count.index] # loop through all alias names
  cname = "${var.serverName}.${var.dnsZone}."
  ttl = 10
}

resource "local_file" "known_hosts" {
  content = join(" "
    ,[ "${var.serverName}.${var.dnsZone}"
    , local.publicSsh ]
  )
  filename        = "./gen/known_hosts"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  content = templatefile("./template/ssh-template.sh", {
    devopsUsername = var.devopsUsername,
    hostDomain = "${var.serverName}.${var.dnsZone}"
  })
  filename        = "./bin/ssh.sh"
}

resource "local_file" "scp_script" {
  content = templatefile("./template/scp-template.sh", {
    devopsUsername = var.devopsUsername,
    hostDomain = "${var.serverName}.${var.dnsZone}"
  })
  filename        = "./bin/scp.sh"
}


