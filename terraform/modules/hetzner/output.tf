output "server_ips" {
  value = {
    for key, server in hcloud_server.machine :
    server.name => {
      public_ip  = server.ipv4_address
      private_ip = hcloud_server_network.machine[key].ip
    }
  }
}

output "network_id" {
  value = hcloud_network.main.id
}
