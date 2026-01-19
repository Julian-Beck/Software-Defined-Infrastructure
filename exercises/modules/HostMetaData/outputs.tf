output "instance_serverName" {
    description = "Name"
    value = var.name
    }

output "instance_public_ip4" {
    description = "public ipv4"
    value = var.ipv4_address
    }

output "instance_public_ip6" {
    description = "public ipv4"
    value = var.ipv6_address
    }
    
output "instance_dataCenter" {
    description = "data_center"
    value = var.location
    }

output "instance_volumeLinuxDevice" {
    description = "Linux device of volume"
    value = var.volume_linuxdevice
}
