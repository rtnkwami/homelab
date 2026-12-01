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

resource "aws_s3_object" "talos_openid_configuration" {
  provider = aws.cloudflare_r2

  bucket  = "homelab-oidc"
  key     = local.talos_oidc_openid_configuration_key
  content = local.talos_oidc_openid_configuration
  etag    = md5(local.talos_oidc_openid_configuration)
}

resource "aws_s3_object" "talos_jwks" {
  provider = aws.cloudflare_r2

  bucket  = "homelab-oidc"
  key     = local.talos_oidc_jwks_key
  content = local.talos_oidc_jwks
  etag    = md5(local.talos_oidc_jwks)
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
