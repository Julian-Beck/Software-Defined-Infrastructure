variable "hcloud_token" {
  nullable = false
  sensitive = true
}

variable "devopsUsername" {
  type = string
  default = "devops"
}