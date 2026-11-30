terraform {
  backend "s3" {
    bucket = "niovial-homelab"
    key = "terraform.tfstate"
    encrypt = true
    use_lockfile = true
  }
}
