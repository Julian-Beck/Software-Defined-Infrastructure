# Issues
## Error when creating public IP separate from host
### Affected exercises:
  - [28: Creating a subnet](../Exercises/Ex28.md)
  - [29: Installing an application level gateway](../Exercises/Ex29.md)
### Problem:
There are two approaches for creating the public IP address separately from the host:  
1. Creating the **IP address before the server** by setting `public_net` in `server`:
```
resource "hcloud_server" "server" {
    ...
    public_net {
        ipv4 = hcloud_primary_ip.main.id
    }
}
```  
When creating an IP address independently, the IP resource is forced to set one of these arguments: `location`, `datacenter`, or `assignee_id`, because an IP address cannot just be created → it needs to be located at the same location as the server to be assignable.  
But NONE of these arguments actually works:

  - `datacenter` is deprecated and no longer works.
  - `location` should work but is not accepted.
  - `assignee_id` throws a cycle dependency error, but this can be avoided with the second approach (workaround).
### Workaround: 
 2. Creating the **server before the IP address** by using `assignee_id` in IP resource:
```
resource "hcloud_primary_ip" "main" {
    ...
    assignee_id   = hcloud_server.gateway.id
}
```
!**Removing the `public_net` from the server** is necessary to avoid any cycle dependencies.

Unfortunately, this throws a different error because the IP address tries to bind to the host which is already online.
IP addresses can only be assigned to hosts that are offline.
In our case this error can be ignored, because cloud-init restarts the host after updating and upgrading the system, and during the restart the host is offline for a short time and the IP can be assigned.

**This is the only way to create an IP address separately from its host. Since this is really inconvenient and unstable, we avoid creating IP addresses separately.**

### Solution
If it is not necessary to create the IP separately, their creation can be combined with the host like this:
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
This avoids every problem and error that occurred with the approaches explained above.