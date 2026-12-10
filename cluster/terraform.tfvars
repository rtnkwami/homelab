cluster_name = "homelab"

network_cidr = "10.128.0.0/16"

tailnet = "taildbf360.ts.net"

controlplane_server_type = "cpx22"

versions = {
  talos              = "v1.14.8"
  k8s                = "v1.36.1"
  hcloud_ccm         = "1.36.0"
  tuppr              = "0.5.16"
  talos_ccm          = "0.5.8"
  hcloud_csi         = "2.23.0"
  cilium             = "1.20.1"
  gwAPI              = "v1.6.1"
  cluster_autoscaler = "9.59.0"
  metrics_server     = "3.14.0"
  spegel             = "0.7.4"
}

oidc = {
  issuer    = "oidc.homelab.niovial.io"
  audiences = ["sts.amazonaws.com"]
}
