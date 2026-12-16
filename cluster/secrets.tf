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
