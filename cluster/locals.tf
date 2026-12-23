data "aws_caller_identity" "current" {}

locals {
  hcloud_zones    = ["nbg1", "fsn1", "hel1"]
  oidc_issuer_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.oidc.issuer}"

  _nodepool_server_types = ["cx23", "cx33", "cx43"]

  _autoscaler_nodepools = flatten([
    for pool, config in local._nodepools : [
      for type in local._nodepool_server_types : [
        for zone in local.hcloud_zones : {
          name          = "${pool}-${type}-${zone}"
          instance_type = type
          location      = zone
          labels        = config.labels
          taints        = config.taints
          min           = config.min
          max           = config.max
        }
      ]
    ]
  ])

  _nodepools = {
    general = {
      min = 0
      max = 20
      labels = {
        "node.niovial.io/pool" = "general"
      }
      taints = []
    }

    database = {
      min = 0
      max = 20
      labels = {
        "node.niovial.io/pool" = "database"
      }
      taints = [{
        key    = "node.niovial.io/pool"
        value  = "database"
        effect = "NoSchedule"
      }]
    }
  }
}
