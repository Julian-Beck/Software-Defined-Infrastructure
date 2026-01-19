# variable.tf
variable "name" {
  type = string
  nullable = false
}

variable "ipv4_address" { 
  type = string
  nullable = false
}

variable "ipv6_address" { 
  type = string
  nullable = false
}

variable "location" { 
  type = string
  nullable = false
}

variable "volume_linuxdevice" {
  type = string
  nullable = true
  default = "no volume"
}