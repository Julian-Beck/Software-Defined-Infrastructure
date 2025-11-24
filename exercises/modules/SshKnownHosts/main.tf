resource "local_file" "known_hosts" {
  content = join(" "
    ,[ var.serverNameOrIp
    , var.serverHostPublicKey ]
  )
  filename        = "gen/known_hosts"
  file_permission = "644"
}

resource "local_file" "ssh_script" {
  content = templatefile("${path.module}/tpl/ssh-template.yml", {
    username = var.loginUsername,
    ip = var.serverNameOrIp
  })
  filename        = "bin/ssh.sh"
}

resource "local_file" "scp_script" {
  content = templatefile("${path.module}/tpl/scp-template.yml", {
    username = var.loginUsername,
    ip = var.serverNameOrIp
  })
  filename        = "bin/scp.sh"
}