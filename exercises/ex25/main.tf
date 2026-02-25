# Define Hetzner cloud provider
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
    dns = {
      source = "hashicorp/dns"
    }
    acme = {
      source  = "vancluever/acme"
    }
  }
  required_version = ">= 0.13"
}

# Configure the Hetzner Cloud API token
provider "hcloud" {
  token = var.hcloud_token
}


provider "acme" {
  server_url = "https://acme-staging-v02.api.letsencrypt.org/directory"

  # Production:
  # server_url = "https://acme-v02.api.letsencrypt.org/directory"
}

# private SSH-Key Server
resource "tls_private_key" "host" {
  algorithm   = "RSA"
}

resource "acme_registration" "reg" {
  account_key_pem = tls_private_key.host.private_key_pem
  email_address   = "se109@hdm-stuttgart.de"
}

resource "acme_certificate" "certificate" {
  account_key_pem           = acme_registration.reg.account_key_pem
  common_name               = "${var.dnsZone}"
  # www -> does not work because its blocked by "encripti"-website
  subject_alternative_names = ["www.${var.dnsZone}", "mail.${var.dnsZone}", "${var.serverName}.${var.dnsZone}"]
      
  dns_challenge {
    provider = "rfc2136"

    config = {
      RFC2136_NAMESERVER     = "ns1.hdm-stuttgart.cloud"
      RFC2136_TSIG_ALGORITHM = "hmac-sha512"
      RFC2136_TSIG_KEY       = "g8.key."
      RFC2136_TSIG_SECRET    = var.dns_secret # Relates to environment variable TF_VAR_dns_secret
    }
  }
}

resource "local_file" "certificate_pem" {
  content = acme_certificate.certificate.certificate_pem
  filename = "${path.module}/gen/certificate.pem"
}
resource "local_file" "private_pem" {
  content = acme_certificate.certificate.private_key_pem
  filename = "${path.module}/gen/private.pem"
}

resource "local_file" "private_key_ssh" {
  content = tls_private_key.host.private_key_openssh
  filename = "${path.module}/gen/ssh_key"
  
}

resource "local_file" "public_key_ssh" {
  content = tls_private_key.host.public_key_openssh
  filename = "${path.module}/gen/ssh_key.pub"
}

# dns not necessary? -> next exercise