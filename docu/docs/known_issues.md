# Known issues

## Seperate IP creation bug
### Problem:
There are two approaches for creating the public IP address seperatly from the host:  
1. Creating the **IP address before the server** by setting `public net` in `server`:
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
and also **removing the `public net` from the server** to avoid any cycle dependencies

!TODO: Explain IP assign error if server online:  
This creates yet another problem, because the server is created before the IP address and  
