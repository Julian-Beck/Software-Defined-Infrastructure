variable "hcloud_token" {
  nullable = false
  sensitive = true
}

variable "devopsUsername" {
  type = string
  default = "devops"
}

variable "gateway_private_ip" {
  type = string
  default = "10.0.1.20"
}

