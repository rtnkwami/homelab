resource "helm_release" "flux_operator" {
  depends_on = [
    data.talos_cluster_health.this,
    helm_release.cilium
  ]

  provider = helm.deploy

  name             = "flux-operator"
  chart            = "flux-operator"
  repository       = "oci://ghcr.io/controlplaneio-fluxcd/charts/"
  namespace        = "flux-system"
  create_namespace = true

  values = [
    yamlencode({
      nodeSelector = {
        "node-role.kubernetes.io/control-plane" = ""
      }
      tolerations = [{
        key      = "node-role.kubernetes.io/control-plane"
        operator = "Exists"
      }]
    })
  ]

  # NOTE: Managed by flux instead of terraform, because it doesn't need to exist during cluster bootstrap
  lifecycle {
    ignore_changes = all
  }
}
