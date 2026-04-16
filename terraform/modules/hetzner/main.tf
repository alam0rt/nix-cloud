provider "hcloud" {}

resource "hcloud_network" "main" {
  name     = "${var.prefix}-network"
  ip_range = var.private_network_cidr
}

resource "hcloud_network_subnet" "main" {
  type         = "cloud"
  network_id   = hcloud_network.main.id
  network_zone = var.network_zone
  ip_range     = var.private_subnet_cidr
}

resource "hcloud_server" "machine" {
  for_each = var.machines

  lifecycle {
    ignore_changes = [user_data]
  }

  name        = "${var.prefix}-${each.key}"
  image       = each.value.image
  server_type = each.value.size
  location    = var.zone

  user_data = templatefile(
    "${path.module}/templates/cloud-init.tmpl",
    { ssh_public_keys = var.ssh_public_keys }
  )

  firewall_ids = [hcloud_firewall.main.id]
}

resource "hcloud_server_network" "machine" {
  for_each  = hcloud_server.machine
  server_id = each.value.id
  subnet_id = hcloud_network_subnet.main.id
}

resource "hcloud_firewall" "main" {
  name = "${var.prefix}-firewall"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = var.ssh_whitelist
  }

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = var.ingress_whitelist
  }

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "443"
    source_ips = var.ingress_whitelist
  }
}
