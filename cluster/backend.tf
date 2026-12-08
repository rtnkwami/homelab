terraform {
  backend "s3" {
    bucket       = "niovial-homelab-talos"
    key          = "terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
