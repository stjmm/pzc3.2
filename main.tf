terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
}

variable "hcloud_token" {
  sensitive = true
}

provider "hcloud" {
  token = var.hcloud_token
}

resource "hcloud_network" "private_net" {
  name     = "gitea-net"
  ip_range = "10.0.0.0/16"
}

resource "hcloud_network_subnet" "gitea_subnet" {
  network_id   = hcloud_network.private_net.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.1.0/24"
}

resource "hcloud_ssh_key" "default" {
  name       = "my-key"
  public_key = file("~/.ssh/id_ed25519.pub")
}

locals {
  db_user     = "gitea"
  db_password = "password"
  db_name     = "gitea"
  db_ip       = "10.0.1.5"
}

resource "hcloud_server" "db" {
  name        = "gitea-db"
  image       = "ubuntu-22.04"
  server_type = "cx23"
  location    = "hel1"
  ssh_keys    = [hcloud_ssh_key.default.id]

  network {
    network_id = hcloud_network.private_net.id
    ip         = local.db_ip
  }

  user_data = templatefile("${path.module}/scripts/db-cloud-init.tftpl", {
    db_user     = local.db_user
    db_password = local.db_password
    db_name     = local.db_name
  })
}

resource "hcloud_firewall" "db_firewall" {
  name = "db-protection"
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  apply_to {
    server = hcloud_server.db.id
  }
}

resource "hcloud_volume" "gitea_data" {
  name      = "gitea-data-vol"
  size      = 10
  server_id = hcloud_server.app.id
  automount = true
  format    = "ext4"
}

resource "hcloud_server" "app" {
  name        = "gitea-app"
  image       = "ubuntu-22.04"
  server_type = "cx23"
  location    = "hel1"
  ssh_keys    = [hcloud_ssh_key.default.id]

  network {
    network_id = hcloud_network.private_net.id
  }

  user_data = templatefile("${path.module}/scripts/app-cloud-init.tftpl", {
    db_ip       = local.db_ip
    db_user     = local.db_user
    db_password = local.db_password
    db_name     = local.db_name
  })
  
  depends_on = [hcloud_server.db]
}

output "gitea_url" {
  value = "http://${hcloud_server.app.ipv4_address}:3000"
}
