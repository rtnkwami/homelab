resource "tls_private_key" "this" {
  algorithm = "RSA"
}

resource "random_uuid" "this" {}

# NOTE: The ssh key is used specifically to ensure that during
# the creation of servers, Hetzner does not send me an email.
resource "hcloud_ssh_key" "this" {
  name       = "useless-ssh-key-${random_uuid.this.id}"
  public_key = tls_private_key.this.public_key_openssh
}

resource "hcloud_firewall" "cluster" {
  name = "block-inbound-node-access"
}

resource "hcloud_server" "controlplane_0" {

  name         = "controlplane-0"
  server_type  = var.controlplane_server_type
  location     = "nbg1"
  image        = imager_image.tailscale.image_id
  user_data    = data.talos_machine_configuration.bootstrap.machine_configuration
  ssh_keys     = [hcloud_ssh_key.this.id]
  firewall_ids = [hcloud_firewall.cluster.id]

  public_net {
    ipv4_enabled = true
  }

  labels = {
    "node.niovial.io/pool" = "controlplane"
  }

  lifecycle {
    ignore_changes = [
      image,
      user_data,
      location,
      server_type,
      ssh_keys
    ]
  }
}

resource "hcloud_server_network" "controlplane_0" {
  server_id = hcloud_server.controlplane_0.id
  subnet_id = hcloud_network_subnet.cluster.id
}

resource "hcloud_server" "controlplane_1" {
  depends_on = [hcloud_server_network.controlplane_0]

  name         = "controlplane-1"
  server_type  = var.controlplane_server_type
  location     = "fsn1"
  image        = imager_image.tailscale.image_id
  user_data    = data.talos_machine_configuration.bootstrap.machine_configuration
  ssh_keys     = [hcloud_ssh_key.this.id]
  firewall_ids = [hcloud_firewall.cluster.id]

  public_net {
    ipv4_enabled = true
  }

  labels = {
    "node.niovial.io/pool" = "controlplane"
  }

  lifecycle {
    ignore_changes = [
      image,
      user_data,
      location,
      server_type,
      ssh_keys
    ]
  }
}

resource "hcloud_server_network" "controlplane_1" {
  server_id = hcloud_server.controlplane_1.id
  subnet_id = hcloud_network_subnet.cluster.id
}

resource "hcloud_server" "controlplane_2" {
  depends_on = [hcloud_server_network.controlplane_1]

  name         = "controlplane-2"
  server_type  = var.controlplane_server_type
  location     = "hel1"
  image        = imager_image.tailscale.image_id
  user_data    = data.talos_machine_configuration.bootstrap.machine_configuration
  ssh_keys     = [hcloud_ssh_key.this.id]
  firewall_ids = [hcloud_firewall.cluster.id]

  public_net {
    ipv4_enabled = true
  }

  labels = {
    "node.niovial.io/pool" = "controlplane"
  }

  lifecycle {
    ignore_changes = [
      image,
      user_data,
      location,
      server_type,
      ssh_keys
    ]
  }
}

resource "hcloud_server_network" "controlplane_2" {
  server_id = hcloud_server.controlplane_2.id
  subnet_id = hcloud_network_subnet.cluster.id
}

