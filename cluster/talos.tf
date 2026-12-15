resource "talos_machine_secrets" "this" {}

resource "talos_machine" "controlplane_0" {
  depends_on = [hcloud_server_network.controlplane_2]

  node     = hcloud_server_network.controlplane_0.ip
  endpoint = hcloud_load_balancer_network.this.ip

  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.bootstrap.machine_configuration

  # NOTE: Orginally, I used image here so that talos_machine would manage the
  # OS of the nodes, however, since I will be using immutable clusters, this field
  # is no longer needed.
  image                           = data.talos_image_factory_urls.this.urls.installer
  drain_on_upgrade                = false
  ignore_kubernetes_upgrade_drift = true

  lifecycle {
    ignore_changes = [image]
  }
}

resource "talos_machine" "controlplane_1" {
  depends_on = [talos_machine.controlplane_0]

  node     = hcloud_server_network.controlplane_1.ip
  endpoint = hcloud_load_balancer_network.this.ip

  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.bootstrap.machine_configuration

  image                           = data.talos_image_factory_urls.this.urls.installer
  drain_on_upgrade                = false
  ignore_kubernetes_upgrade_drift = true

  lifecycle {
    ignore_changes = [image]
  }
}

resource "talos_machine" "controlplane_2" {
  depends_on = [talos_machine.controlplane_1]

  node     = hcloud_server_network.controlplane_2.ip
  endpoint = hcloud_load_balancer_network.this.ip

  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.bootstrap.machine_configuration

  image                           = data.talos_image_factory_urls.this.urls.installer
  drain_on_upgrade                = false
  ignore_kubernetes_upgrade_drift = true

  lifecycle {
    ignore_changes = [image]
  }
}

resource "talos_cluster" "this" {
  depends_on = [talos_machine.controlplane_2]

  control_plane_nodes = [
    hcloud_server_network.controlplane_0.ip,
    hcloud_server_network.controlplane_1.ip,
    hcloud_server_network.controlplane_2.ip
  ]
  client_configuration = talos_machine_secrets.this.client_configuration
  kubernetes_version   = var.versions.k8s

  node     = hcloud_server_network.controlplane_0.ip
  endpoint = hcloud_load_balancer_network.this.ip

  timeouts = {
    create = "10m"
  }
}

data "talos_cluster_health" "this" {
  depends_on = [talos_machine.controlplane_2]

  client_configuration = talos_machine_secrets.this.client_configuration
  # NOTE: I have no idea why, but if I set this to false, this healthcheck hangs forever
  skip_kubernetes_checks = true
  control_plane_nodes = [
    hcloud_server_network.controlplane_0.ip,
    hcloud_server_network.controlplane_1.ip,
    hcloud_server_network.controlplane_2.ip
  ]
  endpoints = [hcloud_load_balancer_network.this.ip]
}

data "talos_client_configuration" "this" {
  depends_on = [talos_cluster.this]

  cluster_name         = var.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  nodes = [
    hcloud_server_network.controlplane_0.ip,
    hcloud_server_network.controlplane_1.ip,
    hcloud_server_network.controlplane_2.ip
  ]
  endpoints = [hcloud_load_balancer_network.this.ip]
}

resource "talos_cluster_kubeconfig" "this" {
  depends_on = [talos_cluster.this]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = hcloud_server_network.controlplane_0.ip
  endpoint             = hcloud_load_balancer_network.this.ip
}


