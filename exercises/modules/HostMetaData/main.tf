# main.tf
resource "local_file" "hostdata" {
  content = templatefile(
    "${path.module}/tpl/hostdata.json", {
    name = var.name,
    ip4 = var.ipv4_address
    ip6 = var.ipv6_address    
    location = var.location
  })
  filename        = "gen/${var.name}.json" 
}