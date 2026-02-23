# Known issues

## Error when creating public IP seperate to host
### Problem:
There are two approaches for creating the public IP address seperatly from the host:  
1. Creating the **IP addre4erver** by setting `public net` in `server`:
```
resource "hcloud_server" "server" {
    ...
    public_net {
        ipv4 = hcloud_primary_ip.main.id
    }
}
```  
When creating an IP adress idependently the IP ressource is forced to set one of these arguments: `location`, `datacenter` or `assignee_id`, because an IP address cannot just be created -> it needs to be located as the same location as the server to be assignable.  
But NONE of these arguments actually works:
    - `datacenter` is deprecated and no longer works
    - `location` should work but is not accepted
    - `assignee_id` throws an cycle dependency error, but this can be avoided with the second appoach (workaround)
### Workaround: 
 2. Creating the **server before the IP address** by using `assignee_id` in IP ressource:
```
resource "hcloud_primary_ip" "main" {
    ...
    assignee_id   = hcloud_server.gateway.id
}
```
!**Removing the `public net` from the server** is necessary to avoid any cycle dependencies.

Unfortunaly this throws a different error, because the IP address tries to bind to the host which is already online.
IP addresses can only be assigned to host that are offline.
In our case this error can be ignored, because cloud-init restarts the host after updating und upgrading the system and during the restart the host is offline for a short time and the IP cann be assigned.

**Altough we are not really comfortable with this workaround, its the only one that works and we can fall back on.**

### Solution
If it is not necessary to create the IP seperatly, its creation can be combined with the host like this:
```
resource "hcloud_server" "gateway" {
  ...
  
  network {
    network_id = hcloud_network.privateNet.id
    ip         = var.gateway_private_ip
  }

  public_net {
    ipv4_enabled = true
    ipv6_enabled = true
  }
}
```
This avoids every problem and error that occured with the approaches explained above.