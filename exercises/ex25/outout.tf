output "instance_public_ip" {
    description = "public ipv4"
    value = hcloud_server.mainServer.ipv4_address
    }
    
output "instance_dataCenter" {
    description = "data_center"
    value = hcloud_server.mainServer.datacenter
    }

output "instance_serverName" {
    description = "Name"
    value = hcloud_server.mainServer.name
    }

