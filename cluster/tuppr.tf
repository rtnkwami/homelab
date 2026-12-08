# NOTE: Tuppr is used solely for talos node upgrades. When it comes to
# Kubernetes upgrades, talos_cluster handles the entire upgrade process,
# even for nodes created via cluster autoscaler. As such it sn't necessary
# for tuppr to take over k8s upgrades. However, when it comes to talos os
# upgrades themselves, there is no way to propagate os upgrades to autoscaled
# nodes. Because of this, tuppr exists to take over such upgrades.

resource "helm_release" "tuppr" {
  depends_on = [data.talos_cluster_health.this]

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

