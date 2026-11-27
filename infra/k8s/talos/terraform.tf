terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.73.0"
    }

    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "1.70.2"
    }

    talos = {
      source  = "siderolabs/talos"
      version = "0.12.0"
    }

    tls = {
      source  = "hashicorp/tls"
      version = "4.4.2"
    }

    imager = {
      source  = "hcloud-talos/imager"
      version = "1.0.26"
    }

    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }

    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "3.3.0"
    }

    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
  }
}
