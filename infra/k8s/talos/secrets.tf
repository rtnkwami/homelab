resource "aws_secretsmanager_secret" "talosconfig" {
  name = "homelab/talosconfig"
}

resource "aws_secretsmanager_secret_version" "talosconfig" {
  secret_id                = aws_secretsmanager_secret.talosconfig.id
  secret_string_wo         = data.talos_client_configuration.this.talos_config
  secret_string_wo_version = 1
}

resource "aws_secretsmanager_secret" "kubeconfig" {
  name = "homelab/kubeconfig"
}

resource "aws_secretsmanager_secret_version" "kubeconfig" {
  secret_id                = aws_secretsmanager_secret.kubeconfig.id
  secret_string_wo         = talos_cluster_kubeconfig.this.kubeconfig_raw
  secret_string_wo_version = 1
}
