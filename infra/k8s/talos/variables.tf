variable "cluster_name" {
  type = string
}

variable "tailnet" {
  type = string
}

variable "oidc" {
  type = object({
    issuer    = string
    audiences = list(string)
  })
}

variable "network_cidr" {
  type    = string
  default = "10.128.0.0/16"
}

variable "controlplane_server_type" {
  type = string
}

variable "kubeconfig_path" {
  type    = string
  default = ".config/kubeconfig"
}

variable "talosconfig_path" {
  type    = string
  default = ".config/talosconfig"
}

variable "versions" {
  type = map(string)
}


# NOTE: Sensitive credentials

variable "tailscale_authkey" {
  sensitive = true
}

variable "hcloud_token" {
  sensitive = true
}
