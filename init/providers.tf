provider "aws" {
  region = var.aws_region
}

provider "aws" {
  alias  = "cloudflare_r2"
  region = var.aws_region

  access_key = var.homelab_oidc_access_key_id
  secret_key = var.homelab_oidc_secret_access_key

  skip_credentials_validation = true
  skip_region_validation      = true
  skip_requesting_account_id  = true

  endpoints {
    s3 = "https://${var.cloudflare_account_id}.r2.cloudflarestorage.com"
  }
}
