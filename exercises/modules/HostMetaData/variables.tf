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
  type = list(string)
  nullable = false
}

variable "location" { 
  type = list(string)
  nullable = false
}