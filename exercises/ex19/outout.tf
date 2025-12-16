output "instance_public_ip" {
    description = "It hurts when Ip"
    value = hcloud_server.helloServer.ipv4_address
    }
    
output "instance_dataCenter" {
    description = "data_center"
    value = hcloud_server.helloServer.datacenter
    }

output "instance_serverName" {
    description = "Name"
    value = hcloud_server.helloServer.name
    }

output "instance_volumeLinuxDevice" {
    description = "Linux device of volume"
    value = hcloud_volume.volume01.linux_device
    }
