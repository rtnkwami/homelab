locals {
  tailscale_snapshot_name  = "talos-${var.versions.talos}-tailscale-x86"
  util_linux_snapshot_name = "talos-${var.versions.talos}-x86"
}

data "talos_image_factory_extensions_versions" "tailscale" {
  talos_version = var.versions.talos

  # NOTE: The reaosn the util-linux-tools extension was added was because without it,
  # linkerd-cni will be unable to start. -> https://github.com/siderolabs/extensions/pull/390
  # See also the linked issues within that PR -> https://github.com/linkerd/linkerd2/issues/7945
  filters = {
    names = ["tailscale", "util-linux-tools"]
  }
}

resource "talos_image_factory_schematic" "tailscale" {
  schematic = yamlencode({
    customization = {
      systemExtensions = {
        officialExtensions = data.talos_image_factory_extensions_versions.tailscale.extensions_info.*.name
      }
    }
  })
}

data "talos_image_factory_urls" "tailscale" {
  talos_version = var.versions.talos
  schematic_id  = talos_image_factory_schematic.tailscale.id
  platform      = "hcloud"
}

resource "imager_image" "tailscale" {
  image_url    = data.talos_image_factory_urls.tailscale.urls.disk_image
  architecture = "x86"
  server_type  = "cpx22"
  location     = "hel1"
  description  = local.tailscale_snapshot_name

  labels = {
    name      = local.tailscale_snapshot_name
    os        = "talos"
    version   = var.versions.talos
    extension = "tailscale"
  }

  timeouts {
    create = "10m"
  }

  lifecycle {
    create_before_destroy = true
  }
}

data "talos_image_factory_extensions_versions" "util_linux_tools" {
  talos_version = var.versions.talos

  filters = {
    names = ["util-linux-tools"]
  }
}

resource "talos_image_factory_schematic" "util_linux_tools" {
  schematic = yamlencode({
    customization = {
      systemExtensions = {
        officialExtensions = data.talos_image_factory_extensions_versions.util_linux_tools.extensions_info.*.name
      }
    }
  })
}

data "talos_image_factory_urls" "util_linux_tools" {
  talos_version = var.versions.talos
  schematic_id  = talos_image_factory_schematic.util_linux_tools.id
  platform      = "hcloud"
}

resource "imager_image" "util_linux_tools" {
  image_url    = data.talos_image_factory_urls.util_linux_tools.urls.disk_image
  architecture = "x86"
  location     = "hel1"
  server_type  = "cpx22"
  description  = local.util_linux_snapshot_name


  labels = {
    name      = local.util_linux_snapshot_name
    os        = "talos"
    version   = var.versions.talos
    extension = "util-linux-tools"
  }


  timeouts {
    create = "10m"
  }

  lifecycle {
    create_before_destroy = true
  }
}
