locals {
  network_cidr = "10.0.0.0/8"

  network = {
    cluster = cidrsubnet(local.network_cidr, 16, 1) # 10.0.1.0/24
    k8s = {
      pods     = cidrsubnet(local.network_cidr, 8, 244) # 10.244.0.0/16
      services = cidrsubnet(local.network_cidr, 4, 6)   # 10.96.0.0/12
    }
  }
}

resource "hcloud_network" "this" {
  name     = "main"
  ip_range = local.network_cidr
}

resource "hcloud_network_subnet" "cluster" {
  network_id   = hcloud_network.this.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = local.network.cluster
}

