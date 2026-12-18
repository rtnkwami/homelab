resource "aws_secretsmanager_secret" "linkerd_pki" {
  name                    = "homelab/linkerd-pki"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "linkerd_pki" {
  secret_id = aws_secretsmanager_secret.linkerd_pki.id
  secret_string = jsonencode({
    "ca.crt"  = file("${path.module}/certs/root.linkerd.cluster.local.crt")
    "tls.crt" = file("${path.module}/certs/identity.linkerd.cluster.local.crt")
    "tls.key" = file("${path.module}/certs/identity.linkerd.cluster.local.key")
  })
}
