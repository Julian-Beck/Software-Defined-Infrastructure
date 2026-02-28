output "instance_public_ip" {
    description = "public ipv4"
    value = hcloud_server.mainServer.ipv4_address
    }
    
output "instance_location" {
    description = "location"
    value = hcloud_server.mainServer.location
    }
    
output "instance_serverName" {
    description = "Name"
    value = hcloud_server.mainServer.name
    }

