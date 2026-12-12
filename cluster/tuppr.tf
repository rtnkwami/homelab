resource "helm_release" "tuppr" {
  depends_on = [
    data.talos_cluster_health.this,
    helm_release.cilium
  ]

  provider = helm.deploy

  name       = "tuppr"
  chart      = "tuppr"
  repository = "oci://ghcr.io/home-operations/charts"
  version    = var.versions.tuppr
  namespace  = "kube-system"

  values = [
    yamlencode({
      replicaCount = 3
    })
  ]

  lifecycle {
    ignore_changes = all
  }
}

resource "kubectl_manifest" "talos_upgrade" {
  depends_on = [
    helm_release.tuppr,
    hcloud_load_balancer_service.this,
    hcloud_load_balancer_target.this
  ]

  yaml_body = yamlencode({
    apiVersion = "tuppr.home-operations.com/v1alpha1"
    kind       = "TalosUpgrade"
    metadata = {
      name = "cluster"
    }
    spec = {
      talos = {
        version = var.versions.talos
      }
    }
  })
}

