module "talos_state_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket = "niovial-homelab-talos"

  versioning = {
    enabled = true
  }

  lifecycle_rule = [
    {
      id      = "Maintain newest 10 tofu state versions"
      enabled = true
      filter  = {}
      # NOTE:: Expire old versions of terraform state when no longer in use
      noncurrent_version_expiration = {
        newer_noncurrent_versions = 10
        noncurrent_days           = 7
      }
    }
  ]
}

module "eks_state_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket = "niovial-homelab-eks"

  versioning = {
    enabled = true
  }

  lifecycle_rule = [
    {
      id      = "Maintain newest 10 tofu state versions"
      enabled = true
      filter  = {}
      # NOTE:: Expire old versions of terraform state when no longer in use
      noncurrent_version_expiration = {
        newer_noncurrent_versions = 10
        noncurrent_days           = 7
      }
    }
  ]
}
