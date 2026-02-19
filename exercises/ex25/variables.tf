variable "hcloud_token" {
  nullable = false
  sensitive = true
}

variable "dns_secret" {
  nullable = false
  sensitive = true
}

variable "devopsUsername" {
  type = string
  default = "devops"
}

variable "dnsZone" {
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
