resource "helm_release" "talos_ccm" {
  depends_on = [data.talos_cluster_health.this]

  provider = helm.deploy

  name       = "talos-cloud-controller-manager"
  chart      = "talos-cloud-controller-manager"
  repository = "oci://ghcr.io/siderolabs/charts"
  version    = var.versions.talos_ccm
  namespace  = "kube-system"

  values = [yamlencode({
    daemonSet = {
      enabled = true
      k8s = {
        # See cni.config.tf under k8sServiceHost
        serviceHost = "127.0.0.1"
        servicePort = 7445
      }
    }
  })]
}

