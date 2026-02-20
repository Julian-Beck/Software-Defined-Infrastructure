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

provider "dns" {
  update {
    server        = "ns1.hdm-stuttgart.cloud"
    key_name      = "g8.key."  # Corresponding to group 8
    key_algorithm = "hmac-sha512"
    key_secret    = var.dns_secret 
  }
}

resource "dns_a_record_set" "MainRecord" {
  zone = "${var.dnsZone}." # The dot matters!
  name = var.serverName
  addresses = [var.serverIp]
  ttl = 10
}

resource "dns_a_record_set" "BaseRecord" {
  zone = "${var.dnsZone}." 
  addresses = [var.serverIp]
  ttl = 10
}

resource "dns_cname_record" "AliasCnames" {
  count = length(var.serverAliases)
  
  zone = "${var.dnsZone}." 

  name = var.serverAliases[count.index] # loop through all alias names
  cname = "${var.serverName}.${var.dnsZone}."
  ttl = 10
}
