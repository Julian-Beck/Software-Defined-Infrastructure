variable "hcloud_token" {
  nullable = false
  sensitive = true
}

variable "dns_secret" {
  nullable = false
  sensitive = true
}

variable "dnsZone" {
  nullable = false
  sensitive = true
}


variable "serverIp" {
  nullable = false
  sensitive = true
}

variable "serverName" {
  nullable = false
  sensitive = true
}

variable "serverAliases" {
  nullable = false
  sensitive = true
}
