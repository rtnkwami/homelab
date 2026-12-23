data "aws_secretsmanager_secret" "talos_oidc_pki" {
  name = "homelab/talos-oidc-pki"
}

data "aws_secretsmanager_secret_version" "talos_oidc_pki" {
  secret_id = data.aws_secretsmanager_secret.talos_oidc_pki.id
}

locals {
  controlplane_configuration = [
    {
      apiVersion = "v1alpha1"
      kind       = "ExtensionServiceConfig"
      name       = "tailscale"
      environment = [
        "TS_AUTHKEY=${var.tailscale_authkey}",
        "TS_ROUTES=${local.network.cluster}",
      ]
    },
    {
      # Spegel requires this configuration to work properly
      apiVersion = "v1alpha1"
      kind       = "CRICustomizationConfig"
      name       = "prevent-image-layer-discarding"
      content    = <<-EOF
        [plugins."io.containerd.cri.v1.images"]
        discard_unpacked_layers = false
      EOF
    },
    {
      apiVersion     = "v1alpha1"
      kind           = "KubeNetworkConfig"
      podSubnets     = [local.network.k8s.pods]
      serviceSubnets = [local.network.k8s.services]
      # NOTE:
      # The maximum node count in the node subnets would cause ip exhaustion if the
      # default pod count (~110) for k8s was used. Since the cluster pod cidr allocated
      # is not infinite, pod count per node has been reduced.
      nodeCIDRMaskSizeIPv4 = 26
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeFlannelCNIConfig"
      "$patch"   = "delete"
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeProxyConfig"
      enabled    = false
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeNodeConfig"
      nodeIP = {
        validSubnets = [local.network.cluster]
      }
      annotations = {
        "tuppr.home-operations.com/factory-url" = "factory.talos.dev/hcloud-installer"
        "tuppr.home-operations.com/schematic"   = talos_image_factory_schematic.tailscale.id
      }
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeletConfig"
      config = {
        # NOTE: this setting replaces --rotate-server-certificates
        # It requires RotateKubeletServerCertificate to be set to true (which is its default)
        # REF: https://github.com/kubernetes/enhancements/pull/4411#:~:text=When%20the%20feature%20gate%20%60RotateKubeletServerCertificate%60%20is%20true%2C%20then%20%60ServerTLSBootstrap%60%20is%20also%20required%20to%20be%20true%2E,-To
        serverTLSBootstrap = true
      }
      clusterDNS = [cidrhost(local.network.k8s.services, 10)]
      extraArgs = {
        cloud-provider = "external"
      }
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeControllerManagerConfig"
      extraArgs = {
        cloud-provider = "external"
      }
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeServiceAccountConfig"
      issuer = {
        issuerURL  = "https://${var.oidc.issuer}"
        privateKey = jsondecode(data.aws_secretsmanager_secret_version.talos_oidc_pki.secret_string)["private-key"]
      }
      accepted = {
        audiences = var.oidc.audiences
      }
    },
    {
      apiVersion = "v1alpha1"
      kind       = "KubeTalosAPIAccessConfig"
      # NOTE: talos-ccm requires os:reader; tuppr requires os:admin
      allowedRoles                = ["os:admin", "os:reader"]
      allowedKubernetesNamespaces = ["kube-system"]
    },
    {
      machine = {
        certSANs = [hcloud_load_balancer_network.this.ip]
      }
      cluster = {
        externalCloudProvider = {
          enabled = true
        }
        etcd = {
          advertisedSubnets = [local.network.cluster]
        }
      }
    }
  ]
}

# NOTE:: 
data "talos_machine_configuration" "bootstrap" {
  cluster_name       = var.cluster_name
  machine_type       = "controlplane"
  machine_secrets    = talos_machine_secrets.this.machine_secrets
  cluster_endpoint   = "https://${hcloud_load_balancer_network.this.ip}:6443"
  talos_version      = var.versions.talos
  kubernetes_version = var.versions.k8s
  config_patches     = [for document in local.controlplane_configuration : yamlencode(document)]
}

locals {
  worker_configuration = {
    for pool in local._autoscaler_nodepools : pool.name => [
      {
        apiVersion = "v1alpha1"
        kind       = "CRICustomizationConfig"
        name       = "prevent-image-layer-discarding"
        content    = <<-EOF
          [plugins."io.containerd.cri.v1.images"]
          discard_unpacked_layers = false
        EOF
      },
      {
        apiVersion = "v1alpha1"
        kind       = "KubeletConfig"
        config = {
          # NOTE: this setting replaces --rotate-server-certificates
          # It requires RotateKubeletServerCertificate to be set to true (which is its default)
          # REF: https://github.com/kubernetes/enhancements/pull/4411#:~:text=When%20the%20feature%20gate%20%60RotateKubeletServerCertificate%60%20is%20true%2C%20then%20%60ServerTLSBootstrap%60%20is%20also%20required%20to%20be%20true%2E,-To
          serverTLSBootstrap = true
          registerWithTaints = pool.taints
        }
        # NOTE:
        # if this isn't set on worker nodes, kubelet on worker nodes will
        # try to reach kube-dns on the hardcoded original config which would
        # cause them to timeout with an old ip.
        clusterDNS = [cidrhost(local.network.k8s.services, 10)]
        extraArgs = {
          cloud-provider = "external"
        }
      },
      {
        apiVersion = "v1alpha1"
        kind       = "KubeNodeConfig"
        labels     = pool.labels
        annotations = {
          "tuppr.home-operations.com/factory-url" = "factory.talos.dev/hcloud-installer"
          "tuppr.home-operations.com/schematic"   = talos_image_factory_schematic.util_linux_tools.id
        }
      }
    ]
  }
}

data "talos_machine_configuration" "worker" {
  for_each = { for pool in local._autoscaler_nodepools : pool.name => pool }

  cluster_name       = var.cluster_name
  machine_type       = "worker"
  machine_secrets    = talos_machine_secrets.this.machine_secrets
  cluster_endpoint   = "https://${hcloud_load_balancer_network.this.ip}:6443"
  talos_version      = var.versions.talos
  kubernetes_version = var.versions.k8s
  config_patches     = [for config in local.worker_configuration[each.key] : yamlencode(config)]
}
