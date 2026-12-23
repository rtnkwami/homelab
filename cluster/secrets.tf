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
    stringData = {
      network = hcloud_network.this.id
      token   = var.hcloud_token
    }
  })
}

resource "kubectl_manifest" "cluster_autoscaler_config" {
  depends_on = [
    hcloud_load_balancer_service.this,
    hcloud_load_balancer_target.this
  ]

  server_side_apply = true

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Secret"
    metadata = {
      name      = "ca-node-config"
      namespace = "kube-system"
    }
    stringData = {
      node-groups = jsonencode({
        imagesForArch = {
          amd64 = tostring(imager_image.util_linux_tools.image_id)
        }
        nodeConfigs = {
          for pool in local._autoscaler_nodepools : pool.name => {
            firewalls = [hcloud_firewall.cluster.id]
            cloudInit = data.talos_machine_configuration.worker[pool.name].machine_configuration
            labels = merge(
              # NOTE: Although this label is added by default via the k8s control plane, cluster autoscaler
              # sees only the current labels of a node template and not the potential labels. As such,
              # this is needed to prevent issues where workloads with this default node selector
              # fail to schedule.
              {
                "kubernetes.io/os"            = "linux",
                "topology.kubernetes.io/zone" = local._autoscaler_zones[pool.location]
              },
              pool.labels
            )
            taints = pool.taints
          }
        }
      })
    }
  })
}
