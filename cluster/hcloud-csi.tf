resource "helm_release" "hcloud_csi" {
  depends_on = [
    data.talos_cluster_health.this,
    kubectl_manifest.hcloud_secret
  ]

  provider = helm.deploy

  name       = "hcloud-csi"
  chart      = "hcloud-csi"
  repository = "https://charts.hetzner.cloud"
  version    = var.versions.hcloud_csi
  namespace  = "kube-system"

  # helm chart also installs a default storage class  
  values = [
    yamlencode({
      controller = {
        nodeSelector = {
          "node-role.kubernetes.io/control-plane" = ""
        }
        tolerations = [{
          key      = "node-role.kubernetes.io/control-plane"
          operator = "Exists"
        }]
        replicaCount = 3
        topologySpreadConstraints = [{
          topologyKey = "topology.kubernetes.io/zone"
          maxSkew     = 1
          # if other control plane nodes are not ready, wait until ready
          # before attempting to schedule pods
          minDomains        = 3
          whenUnsatisfiable = "DoNotSchedule"
          labelSelector = {
            matchLabels = {
              "app.kubernetes.io/instance"  = "hcloud-csi"
              "app.kubernetes.io/component" = "controller"
            }
          }
          matchLabelKeys = ["pod-template-hash"]
        }]
      }
    })
  ]
}

