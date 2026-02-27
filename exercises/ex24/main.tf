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
  count = var.serverCount
  algorithm   = "ED25519"
}


resource "local_file" "user_data" {
  count = var.serverCount

  content  = templatefile("template/cloud-template.yml", {
     host_ed25519_private = tls_private_key.host[count.index].private_key_openssh
     host_ed25519_public  = tls_private_key.host[count.index].public_key_openssh
     devopsUsername       = var.devopsUsername
     public_ssh_user1 = hcloud_ssh_key.loginUserSonja.public_key
     public_ssh_user2 = hcloud_ssh_key.loginUserJulian.public_key
     public_ssh_user3 = hcloud_ssh_key.loginUserGoik.public_key
     })
     filename = "../gen/cloud-template${count.index}.yml"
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
  count = var.serverCount

  name         =  "${var.serverBaseName}-${count.index}"
  image        =  "debian-13"
  server_type  =  "cx23"  
  user_data    =  local_file.user_data[count.index].content # file(gen/cloud-template.yml)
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
  count = var.serverCount

  zone = "${var.dnsZone}."
  name = hcloud_server.mainServer[count.index].name
  addresses = [hcloud_server.mainServer[count.index].ipv4_address]
  ttl = 10
}

resource "local_file" "known_hosts" {
  content = join("\n", [
    for i in range(length(hcloud_server.mainServer)) :
    "${hcloud_server.mainServer[i].name}.${var.dnsZone} ${tls_private_key.host[i].public_key_openssh}"
  ])
  filename        = "./gen/known_hosts"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  count = var.serverCount

  content = templatefile("./template/ssh-template.sh", {
    devopsUsername = var.devopsUsername,
    hostDomain = "${hcloud_server.mainServer[count.index].name}.${var.dnsZone}"
  })
  filename        = "./bin/ssh-${count.index}.sh"
}

resource "local_file" "scp_script" {
  count = var.serverCount

  content = templatefile("./template/scp-template.sh", {
    devopsUsername = var.devopsUsername,
    hostDomain = "${hcloud_server.mainServer[count.index].name}.${var.dnsZone}"
  })
  filename        = "./bin/scp-${count.index}.sh"
}

module "HostMetaData" {
  count = var.serverCount
  source       = "../modules/HostMetaData"
  name         = hcloud_server.mainServer[count.index].name
  ipv4_address = hcloud_server.mainServer[count.index].ipv4_address
  ipv6_address = hcloud_server.mainServer[count.index].ipv6_address
  location = hcloud_server.mainServer[count.index].location
}