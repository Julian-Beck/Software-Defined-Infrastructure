output "instance_serverName" {
    description = "Name"
    value = var.name
    }

output "instance_public_ip4" {
    description = "It hurts when Ip"
    value = var.ipv4_address
    }

output "instance_public_ip6" {
    description = "It hurts when Ip"
    value = var.ipv6_address
    }
    
output "instance_dataCenter" {
    description = "data_center"
    value = var.location
    }
