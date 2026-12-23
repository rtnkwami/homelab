resource "aws_secretsmanager_secret" "talosconfig" {
  name                    = "homelab/talos/config"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "talosconfig" {
  secret_id                = aws_secretsmanager_secret.talosconfig.id
  secret_string_wo         = data.talos_client_configuration.this.talos_config
  secret_string_wo_version = 1
}

resource "aws_secretsmanager_secret" "kubeconfig" {
  name                    = "homelab/kube/config"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "kubeconfig" {
  secret_id                = aws_secretsmanager_secret.kubeconfig.id
  secret_string_wo         = talos_cluster_kubeconfig.this.kubeconfig_raw
  secret_string_wo_version = 1
}

resource "kubectl_manifest" "hcloud_secret" {
  depends_on = [
    hcloud_load_balancer_service.this,
    hcloud_load_balancer_target.this
  ]

  sensitive_fields = ["stringData"]

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Secret"
    metadata = {
      name      = "hcloud"
      namespace = "kube-system"
    }
    data = {
      network = base64encode(hcloud_network.this.id)
      token   = base64encode(var.hcloud_token)
    }
  })
}

resource "kubectl_manifest" "karpenter_config" {
  depends_on = [
    hcloud_load_balancer_service.this,
    hcloud_load_balancer_target.this
  ]

  sensitive_fields = ["stringData"]

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Secret"
    metadata = {
      name      = "karpenter-config"
      namespace = "flux-system"
    }
    stringData = {
      network_id          = hcloud_network.this.id
      talos_snapshot_name = local.util_linux_snapshot_name
      firewall_id         = hcloud_firewall.cluster.id
      ssh_key_id          = hcloud_ssh_key.this.id
    }
  })
}

resource "kubectl_manifest" "talos_worker_machineconfig" {
  depends_on = [
    hcloud_load_balancer_service.this,
    hcloud_load_balancer_target.this
  ]

  sensitive_fields = ["stringData"]

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Secret"
    metadata = {
      name      = "talos-worker-machineconfig"
      namespace = "kube-system"
    }
    stringData = {
      "worker.yaml" = data.talos_machine_configuration.worker.machine_configuration
    }
  })
}
