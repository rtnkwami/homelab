locals {
  os_snapshot_label = "talos-${var.versions.talos}-tailscale-x86"
  raw_talos_label   = "talos-${var.versions.talos}-x86"
}

data "talos_image_factory_extensions_versions" "this" {
  talos_version = var.versions.talos

  filters = {
    names = ["tailscale"]
  }
}

resource "talos_image_factory_schematic" "this" {
  schematic = yamlencode({
    customization = {
      systemExtensions = {
        officialExtensions = data.talos_image_factory_extensions_versions.this.extensions_info.*.name
      }
    }
  })
}

data "talos_image_factory_urls" "this" {
  talos_version = var.versions.talos
  schematic_id  = talos_image_factory_schematic.this.id
  platform      = "hcloud"
}

resource "imager_image" "this" {
  image_url    = data.talos_image_factory_urls.this.urls.disk_image
  architecture = "x86"
  server_type  = "cpx22"
  location     = "hel1"
  description  = local.os_snapshot_label

  labels = {
    os = local.os_snapshot_label
  }

  timeouts {
    create = "10m"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "talos_image_factory_schematic" "raw_talos" {
  schematic = yamlencode({})
}

data "talos_image_factory_urls" "raw_talos" {
  talos_version = var.versions.talos
  schematic_id  = talos_image_factory_schematic.raw_talos.id
  platform      = "hcloud"
}

resource "imager_image" "raw_talos" {
  image_url    = data.talos_image_factory_urls.raw_talos.urls.disk_image
  architecture = "x86"
  location     = "hel1"
  server_type  = "cpx22"
  description  = local.raw_talos_label

  labels = {
    os = local.raw_talos_label
  }

  timeouts {
    create = "10m"
  }

  lifecycle {
    create_before_destroy = true
  }
}
