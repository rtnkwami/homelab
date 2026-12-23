locals {
  tailnet = {
    controlplane_0 = "controlplane.taildbf360.ts.net"
    controlplane_1 = "controlplane-1.taildbf360.ts.net"
    controlplane_2 = "controlplane-2.taildbf360.ts.net"
  }
}


resource "talos_machine_secrets" "this" {}

ephemeral "talos_cluster_kubeconfig" "this" {
  cluster_name    = var.cluster_name
  machine_secrets = talos_machine_secrets.this.machine_secrets
  endpoint        = "https://${hcloud_load_balancer_network.this.ip}:6443"
}

resource "talos_machine" "controlplane_0" {
  depends_on = [hcloud_server_network.controlplane_2]

  node     = hcloud_server_network.controlplane_0.ip
  endpoint = local.tailnet.controlplane_1

  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.bootstrap.machine_configuration

  # NOTE: Orginally, I used image here so that talos_machine would manage the
  # OS of the nodes, however, since I will be using immutable clusters, this field
  # is no longer needed.
  image                           = data.talos_image_factory_urls.tailscale.urls.installer
  drain_on_upgrade                = true
  kubeconfig_wo                   = ephemeral.talos_cluster_kubeconfig.this.kubeconfig_raw
  ignore_kubernetes_upgrade_drift = true
}

resource "talos_machine" "controlplane_1" {
  depends_on = [talos_machine.controlplane_0]

  node     = hcloud_server_network.controlplane_1.ip
  endpoint = local.tailnet.controlplane_2

  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.bootstrap.machine_configuration

  image                           = data.talos_image_factory_urls.tailscale.urls.installer
  drain_on_upgrade                = true
  kubeconfig_wo                   = ephemeral.talos_cluster_kubeconfig.this.kubeconfig_raw
  ignore_kubernetes_upgrade_drift = true
}

resource "talos_machine" "controlplane_2" {
  depends_on = [talos_machine.controlplane_1]

  node     = hcloud_server_network.controlplane_2.ip
  endpoint = local.tailnet.controlplane_0

  client_configuration  = talos_machine_secrets.this.client_configuration
  machine_configuration = data.talos_machine_configuration.bootstrap.machine_configuration

  image                           = data.talos_image_factory_urls.tailscale.urls.installer
  drain_on_upgrade                = true
  kubeconfig_wo                   = ephemeral.talos_cluster_kubeconfig.this.kubeconfig_raw
  ignore_kubernetes_upgrade_drift = true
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


